import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../game/engine.dart';
import '../../../game/khmer.dart';
import '../../../game/models.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/ornaments.dart';

/// The board (M6): every tile at its slot, higher layers drawn on top and
/// moved a little up-left so the stack looks 3D.
class BoardView extends StatelessWidget {
  const BoardView({super.key, required this.tiles, required this.onTap});

  final List<TileView> tiles;
  final void Function(int id) onTap;

  /// Tiles are 3 wide : 4 tall (72 × 96 in the design).
  static const aspect = 0.75;
  static const maxTileWidth = 72.0;

  @override
  Widget build(BuildContext context) {
    final all = tiles;
    if (all.isEmpty) return const SizedBox.shrink();
    final minX = all.map((t) => t.slot.x).reduce(math.min);
    final maxX = all.map((t) => t.slot.x).reduce(math.max);
    final minY = all.map((t) => t.slot.y).reduce(math.min);
    final maxY = all.map((t) => t.slot.y).reduce(math.max);
    final maxZ = all.map((t) => t.slot.z).reduce(math.max);

    // Size in tiles (a slot unit is half a tile).
    final cols = (maxX - minX + 2) / 2;
    final rows = (maxY - minY + 2) / 2;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          for (final (top, left, fx, fy) in const [
            (true, true, false, false),
            (true, false, true, false),
            (false, true, false, true),
            (false, false, true, true),
          ])
            Positioned(
              top: top ? 6 : null,
              bottom: top ? null : 6,
              left: left ? 6 : null,
              right: left ? null : 6,
              child: KbachCorner(
                color: AppColors.accent.withValues(alpha: 0.5),
                size: 24,
                simple: true,
                flipX: fx,
                flipY: fy,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(
              builder: (context, box) {
                final tileW = math.min(
                  maxTileWidth,
                  math.min(
                    box.maxWidth / (cols + 0.2),
                    box.maxHeight / (rows + 0.3) * aspect,
                  ),
                );
                final tileH = tileW / aspect;
                final depth = tileW * 0.09;
                final width = cols * tileW + maxZ * depth;
                final height = rows * tileH + maxZ * depth;

                // Lower layers first, then top to bottom, left to right.
                final order =
                    [
                      for (final t in all)
                        if (!t.removed) t,
                    ]..sort((a, b) {
                      final z = a.slot.z.compareTo(b.slot.z);
                      if (z != 0) return z;
                      final y = a.slot.y.compareTo(b.slot.y);
                      return y != 0 ? y : a.slot.x.compareTo(b.slot.x);
                    });

                return Center(
                  child: SizedBox(
                    width: width,
                    height: height + 10,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final t in order)
                          Positioned(
                            key: ValueKey('tile-${t.id}'),
                            left:
                                (t.slot.x - minX) / 2 * tileW +
                                (maxZ - t.slot.z) * depth,
                            top:
                                (t.slot.y - minY) / 2 * tileH +
                                (maxZ - t.slot.z) * depth,
                            width: tileW,
                            height: tileH,
                            child: TileWidget(
                              tile: t,
                              onTap: () => onTap(t.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One tile. Its look follows the M6 design: open (ivory, gold border),
/// locked (grey), selected (lifted, gold glow), gold / clock / ice badges.
class TileWidget extends StatelessWidget {
  const TileWidget({super.key, required this.tile, required this.onTap});

  final TileView tile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = tile;
    final iced = t.ice > 0;
    final locked = !t.open;
    final gold = t.special == TileSpecial.gold;

    final Color background;
    final Color borderColor;
    final double borderWidth;
    final Color shadow;
    final Color text;
    if (locked) {
      background = AppColors.lockedSurface;
      borderColor = AppColors.outline;
      borderWidth = 1;
      shadow = const Color(0xFFB8AFA3);
      text = AppColors.onLockedSurface;
    } else if (iced) {
      background = AppColors.iceSurface;
      borderColor = AppColors.iceBorder;
      borderWidth = 2;
      shadow = const Color(0xFFB7D3E4);
      text = AppColors.onIceSurface;
    } else {
      background = gold
          ? AppColors.goldSurface
          : AppColors.surfaceContainerLowest;
      borderColor = t.hinted ? AppColors.success : AppColors.accent;
      borderWidth = t.selected || t.hinted ? 3 : 2;
      shadow = t.slot.z > 0 ? AppColors.accent : const Color(0xFFD4C5AE);
      text = AppColors.onSurface;
    }

    final faceText = t.hidden ? '?' : display(t.face);

    return Semantics(
      button: true,
      label: t.hidden ? 'hidden tile' : 'tile ${t.face}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 120),
          offset: Offset(0, t.selected ? -0.08 : 0),
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.maxWidth.isFinite ? box.maxWidth : 72.0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(size * 0.16),
                        border: Border.all(
                          color: borderColor,
                          width: borderWidth,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: shadow,
                            offset: Offset(0, locked ? 3 : 4),
                          ),
                          if (t.selected)
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.5),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                          if (t.hinted)
                            BoxShadow(
                              color: AppColors.success.withValues(alpha: 0.4),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                        ],
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          faceText,
                          style: TextStyle(
                            fontSize: size * 0.3,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: text,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (gold && !iced)
                    _Badge(
                      size: size,
                      color: AppColors.accent,
                      child: Text(
                        '2x',
                        style: TextStyle(
                          fontSize: size * 0.15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onAccent,
                        ),
                      ),
                    ),
                  if (t.special == TileSpecial.clock && !iced)
                    _Badge(
                      size: size,
                      color: AppColors.primaryContainer,
                      child: Icon(
                        Icons.schedule,
                        size: size * 0.2,
                        color: AppColors.primary,
                      ),
                    ),
                  if (iced)
                    _Badge(
                      size: size,
                      color: AppColors.iceBorder,
                      child: Text(
                        '${t.ice}',
                        style: TextStyle(
                          fontSize: size * 0.16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.size, required this.color, required this.child});

  final double size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = size * 0.32;
    return Positioned(
      top: -d * 0.3,
      right: -d * 0.3,
      child: Container(
        width: d,
        height: d,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.surfaceContainerLowest,
            width: 1.5,
          ),
        ),
        child: child,
      ),
    );
  }
}
