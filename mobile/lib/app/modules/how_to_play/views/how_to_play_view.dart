import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/back_top_bar.dart';
import '../../../widgets/tile_tips.dart';
import '../../auth/widgets/auth_widgets.dart';

/// M16 How to Play: the rules and the special tile tips.
/// Opened from Settings. Only static text, so no controller.
class HowToPlayView extends StatelessWidget {
  const HowToPlayView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const BackTopBar(
              title: 'How to Play',
              backTooltip: 'Back to Settings',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _RuleCard(
                    title: '1. Match two pieces into a word',
                    text:
                        'Tap two open tiles that join to form a real Khmer word.',
                    picture: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          const PictureTile('សា', width: 36),
                          _sign('+'),
                          const PictureTile('លា', width: 36),
                          _sign('='),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'សាលា (school)',
                              style: AppText.titleMd.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _RuleCard(
                    title: '2. Open vs. locked tiles',
                    text:
                        'Only bright ivory tiles with nothing on top and one '
                        'free side can be picked. Grey tiles are locked.',
                    picture: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _labelled(
                          const PictureTile('ក', width: 40),
                          'Open',
                          AppColors.success,
                        ),
                        const SizedBox(width: 32),
                        _labelled(
                          const PictureTile('ប្រ', width: 40, locked: true),
                          'Locked',
                          AppColors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  const _RuleCard(
                    title: '3. Dotted circle ◌ pieces',
                    text:
                        'A dotted circle shows where a vowel ending or '
                        'subscript attaches.',
                    side: PictureTile('ាប់', width: 48),
                  ),
                  const _SmallRule(
                    badge: Text('x3'),
                    title: 'Points & combo',
                    text:
                        'Match quickly in a row to build up to a x3 combo multiplier.',
                  ),
                  const _SmallRule(
                    badge: Icon(Icons.star_rounded, color: AppColors.accent),
                    title: 'Stars & missions',
                    text:
                        'Earn 1 star for clearing a level plus 1 star per mission.',
                  ),
                  const _SmallRule(
                    badge: Icon(Icons.lightbulb, color: AppColors.primary),
                    plain: true,
                    title: 'Hint & Shuffle',
                    text:
                        'Hint highlights a valid pair. Shuffle changes the '
                        'pieces on the remaining tiles. The board can always '
                        'still be finished.',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Special Tile Tips',
                    style: AppText.headlineMd.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final tip in TileTip.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TileTipCard(tip: tip),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _sign(String s) => Text(
    s,
    style: AppText.titleMd.copyWith(color: AppColors.onSurfaceVariant),
  );

  static Widget _labelled(Widget tile, String label, Color color) => Column(
    children: [
      tile,
      const SizedBox(height: 6),
      Text(label, style: AppText.labelSm.copyWith(color: color)),
    ],
  );
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.title,
    required this.text,
    this.picture,
    this.side,
  });

  final String title;
  final String text;

  /// Shown under the text.
  final Widget? picture;

  /// Shown on the right of the text.
  final Widget? side;

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.titleMd.copyWith(color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(
          text,
          style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: side != null
          ? Row(
              children: [
                Expanded(child: words),
                const SizedBox(width: 12),
                side!,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                words,
                if (picture != null) ...[const SizedBox(height: 12), picture!],
              ],
            ),
    );
  }
}

class _SmallRule extends StatelessWidget {
  const _SmallRule({
    required this.badge,
    required this.title,
    required this.text,
    this.plain = false,
  });

  final Widget badge;
  final String title;
  final String text;

  /// Grey circle instead of gold.
  final bool plain;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: plain ? AppColors.surfaceContainer : AppColors.goldSurface,
            shape: BoxShape.circle,
            border: plain ? null : Border.all(color: AppColors.accent),
          ),
          child: DefaultTextStyle.merge(
            style: AppText.labelLg.copyWith(color: AppColors.onGoldSurface),
            child: badge,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppText.titleMd.copyWith(color: AppColors.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: AppText.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
