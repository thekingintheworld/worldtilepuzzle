import 'package:flutter/material.dart';

import '../game/khmer.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The four special tiles, each with a one-line tip (GAME_LOGIC Part 5).
enum TileTip {
  gold('ភា', 'Gold tile – double points!'),
  clock('ទឹក', 'Clock tile – +10 seconds!'),
  ice('ឈើ', 'Ice tile – melts after 2 matches!'),
  fog('?', 'Fog – tiles show ? until they open');

  const TileTip(this.piece, this.text);

  /// The piece on the small tile in the card.
  final String piece;
  final String text;
}

/// "FIRST-TIME TIP · Gold tile – double points!" (M16).
class TileTipCard extends StatelessWidget {
  const TileTipCard({super.key, required this.tip});

  final TileTip tip;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, label) = switch (tip) {
      TileTip.gold => (
        AppColors.goldSurface,
        AppColors.accent,
        AppColors.onGoldSurface,
        AppColors.onGoldSurface,
      ),
      TileTip.clock => (
        AppColors.surfaceContainerLowest,
        AppColors.accent,
        AppColors.onSurface,
        AppColors.primary,
      ),
      TileTip.ice => (
        AppColors.iceSurface,
        AppColors.iceBorder,
        AppColors.onIceSurface,
        AppColors.onIceSurface,
      ),
      TileTip.fog => (
        AppColors.surfaceContainer,
        AppColors.outline,
        AppColors.onSurface,
        AppColors.onSurfaceVariant,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 2),
      ),
      child: Row(
        children: [
          _TipTile(tip: tip),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FIRST-TIME TIP',
                  style: AppText.labelSm.copyWith(
                    color: label,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(tip.text, style: AppText.titleMd.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  const _TipTile({required this.tip});

  final TileTip tip;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tip) {
      TileTip.gold => (
        AppColors.goldSurface,
        AppColors.accent,
        AppColors.onGoldSurface,
      ),
      TileTip.clock => (
        AppColors.surfaceContainerLowest,
        AppColors.accent,
        AppColors.onSurface,
      ),
      TileTip.ice => (
        AppColors.iceSurface,
        AppColors.iceBorder,
        AppColors.onIceSurface,
      ),
      TileTip.fog => (
        AppColors.lockedSurface,
        AppColors.outline,
        AppColors.onLockedSurface,
      ),
    };
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: border,
                  width: tip == TileTip.fog ? 1 : 2,
                ),
              ),
              child: Text(
                tip == TileTip.fog ? '?' : display(tip.piece),
                style: AppText.tileLg.copyWith(color: fg, fontSize: 18),
              ),
            ),
          ),
          if (tip == TileTip.clock)
            const Positioned(
              top: 2,
              right: 3,
              child: Icon(Icons.schedule, size: 12, color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}
