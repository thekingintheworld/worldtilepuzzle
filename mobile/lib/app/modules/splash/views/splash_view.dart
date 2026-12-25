import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../controllers/splash_controller.dart';
import '../../../widgets/ornaments.dart';

/// M1 Splash (docs/design/mobile/m1_splash).
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _KbachFrame(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: LotusOrnament(color: _gold60),
                ),
                Expanded(
                  child: Center(
                    // Shrinks on small phones instead of overflowing.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          _TilesWithTemple(animation: controller.animation),
                          const SizedBox(height: 24),
                          const _Title(),
                        ],
                      ),
                    ),
                  ),
                ),
                _LoadingBar(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _gold70 = Color(0xB3C9A227); // accent / 70%
const _gold60 = Color(0x99C9A227); // accent / 60%
const _gold40 = Color(0x66C9A227); // accent / 40%
const _gold25 = Color(0x40C9A227); // accent / 25%
const _gold20 = Color(0x33C9A227); // accent / 20%

/// Gold border with a thin inner line and a Kbach corner in each corner.
class _KbachFrame extends StatelessWidget {
  const _KbachFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold40, width: 2),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold25),
                ),
              ),
            ),
          ),
          const Positioned(top: 8, left: 8, child: KbachCorner(color: _gold70)),
          const Positioned(
            top: 8,
            right: 8,
            child: KbachCorner(color: _gold70, flipX: true),
          ),
          const Positioned(
            bottom: 8,
            left: 8,
            child: KbachCorner(color: _gold70, flipY: true),
          ),
          const Positioned(
            bottom: 8,
            right: 8,
            child: KbachCorner(color: _gold70, flipX: true, flipY: true),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}

/// Three ivory tiles (ក · សា · លា) in front of the Angkor silhouette.
/// The tiles drop in during the first part of the loading animation.
class _TilesWithTemple extends StatelessWidget {
  const _TilesWithTemple({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Raised a little so the towers show above the tiles.
          Transform.translate(
            offset: const Offset(0, -22),
            child: const AngkorSilhouette(color: _gold20),
          ),
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              // 0 → 1 during the first 35% of the bar.
              final t = Curves.easeOutBack
                  .transform(min(animation.value / 0.35, 1.0));
              return Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 24),
                  child: child,
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _SplashTile(
                    text: 'ក',
                    width: 64,
                    height: 80,
                    angle: -6,
                    dy: 4,
                    fontSize: 22,
                    lineHeight: 30,
                    raised: false,
                  ),
                  SizedBox(width: 12),
                  _SplashTile(
                    text: 'សា',
                    width: 80,
                    height: 96,
                    angle: 0,
                    dy: -8,
                    fontSize: 28,
                    lineHeight: 36,
                    raised: true,
                  ),
                  SizedBox(width: 12),
                  _SplashTile(
                    text: 'លា',
                    width: 64,
                    height: 80,
                    angle: 6,
                    dy: 4,
                    fontSize: 22,
                    lineHeight: 30,
                    raised: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashTile extends StatelessWidget {
  const _SplashTile({
    required this.text,
    required this.width,
    required this.height,
    required this.angle,
    required this.dy,
    required this.fontSize,
    required this.lineHeight,
    required this.raised,
  });

  final String text;
  final double width;
  final double height;

  /// Rotation in degrees.
  final double angle;
  final double dy;
  final double fontSize;
  final double lineHeight;

  /// The center tile has a slightly bigger shadow (tile-ivory vs tile-ivory-back).
  final bool raised;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, dy),
      child: Transform.rotate(
        angle: angle * pi / 180,
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.accent, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.outlineVariant,
                offset: Offset(0, raised ? 4 : 3),
              ),
              BoxShadow(
                color: const Color(0xFF3B2A1A)
                    .withValues(alpha: raised ? 0.18 : 0.14),
                offset: Offset(0, raised ? 8 : 6),
                blurRadius: raised ? 16 : 12,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              height: lineHeight / fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 300,
      child: Column(
        children: [
          Text(
            'ល្បែងផ្គុំពាក្យខ្មែរ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              height: 28 / 20,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Khmer Word Mahjong',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              height: 36 / 28,
              letterSpacing: -0.2,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Match Khmer syllables & build your vocabulary',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 21 / 14,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold loading bar + the current loading message.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.controller});

  final SplashController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: AnimatedBuilder(
        animation: controller.animation,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: LinearProgressIndicator(
                  value: controller.animation.value,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(999),
                  color: AppColors.accent,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  semanticsLabel: 'Loading game',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.message,
              style: const TextStyle(
                fontSize: 12,
                height: 16 / 12,
                letterSpacing: 0.2,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
