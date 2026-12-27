import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../game/models.dart';
import '../../../game/scoring.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_bottom_nav.dart';
import '../../../widgets/cards.dart';
import '../controllers/level_select_controller.dart';

/// M5 Level Select (docs/design/mobile/m5_level_select).
class LevelSelectView extends GetView<LevelSelectController> {
  const LevelSelectView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: const AppBottomNav(current: NavTab.levels),
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          // Read once so the whole list rebuilds when progress changes.
          final stars = controller.progress.value.totalStars;
          final current = controller.current;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _Header(
                stages: controller.levels.length,
                stars: stars,
                maxStars: controller.maxStars,
              ),
              for (final group in controller.groups) ...[
                const SizedBox(height: 24),
                _GroupHeader(group: group, controller: controller),
                const SizedBox(height: 12),
                for (final level in group.levels) ...[
                  _LevelCard(
                    level: level,
                    stars: controller.starsOf(level),
                    isCurrent: level == current,
                    lockText: switch (controller.lockFor(level)) {
                      null => null,
                      final lock => LevelSelectController.lockText(lock),
                    },
                    onTap: () {
                      final locked = controller.open(level);
                      if (locked != null) showInfo(context, locked);
                    },
                  ),
                  if (level != group.levels.last) const SizedBox(height: 8),
                ],
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.stages,
    required this.stars,
    required this.maxStars,
  });

  final int stages;
  final int stars;
  final int maxStars;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Levels',
                style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
              ),
              Text(
                '$stages Khmer word stages',
                style: AppText.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.goldSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.accent, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$stars / $maxStars',
                style: AppText.labelLg.copyWith(
                  color: AppColors.onGoldSurface,
                  fontFeatures: AppText.tabular,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.star_rounded, size: 18, color: AppColors.accent),
            ],
          ),
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group, required this.controller});

  final LevelGroupInfo group;
  final LevelSelectController controller;

  @override
  Widget build(BuildContext context) {
    final lock = controller.groupLock(group);
    return Row(
      children: [
        Expanded(
          child: Text(
            group.title,
            style: AppText.headlineMd.copyWith(
              color: lock == null
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ),
        if (lock == null)
          Text(
            '${controller.groupStars(group)} / ${group.levels.length * 3} ★',
            style: AppText.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
              fontFeatures: AppText.tabular,
            ),
          )
        else
          Pill(
            text: LevelSelectController.lockText(lock),
            background: AppColors.lockedSurface,
            foreground: AppColors.onLockedSurface,
          ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.stars,
    required this.isCurrent,
    required this.lockText,
    required this.onTap,
  });

  final LevelConfig level;
  final int stars;
  final bool isCurrent;

  /// null = unlocked.
  final String? lockText;
  final VoidCallback onTap;

  bool get locked => lockText != null;

  @override
  Widget build(BuildContext context) {
    final titleColor = locked ? AppColors.onLockedSurface : AppColors.onSurface;
    final chipText = locked
        ? AppColors.onLockedSurface
        : AppColors.onSurfaceVariant;

    return Semantics(
      button: true,
      enabled: !locked,
      label:
          'Level ${level.level}, ${level.title}'
          '${locked ? ', locked' : ', $stars of 3 stars'}',
      excludeSemantics: true,
      child: Material(
        color: locked
            ? AppColors.lockedSurface
            : AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isCurrent
                ? AppColors.accent
                : (locked ? AppColors.outline : AppColors.outlineVariant),
            width: isCurrent ? 2 : 1,
          ),
        ),
        elevation: locked ? 0 : 0.5,
        shadowColor: const Color(0x223B2A1A),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _NumberBox(
                  level: level.level,
                  current: isCurrent,
                  locked: locked,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            level.title,
                            style: AppText.titleMd.copyWith(color: titleColor),
                          ),
                          if (isCurrent) const Pill.gold(text: 'Current'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final mission in level.missions)
                            Pill(
                              text: missionShortText(mission),
                              foreground: chipText,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (locked)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 22,
                        color: AppColors.onLockedSurface,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lockText!,
                        style: AppText.labelSm.copyWith(
                          color: AppColors.onLockedSurface,
                          fontFeatures: AppText.tabular,
                        ),
                      ),
                    ],
                  )
                else
                  StarRow(stars: stars),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  const _NumberBox({
    required this.level,
    required this.current,
    required this.locked,
  });

  final int level;
  final bool current;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = locked
        ? (AppColors.surfaceContainer, AppColors.onLockedSurface)
        : current
        ? (AppColors.goldSurface, AppColors.onGoldSurface)
        : (AppColors.primary, AppColors.onPrimary);
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: current ? Border.all(color: AppColors.accent) : null,
      ),
      child: Text(
        '$level',
        style: AppText.headlineMd.copyWith(
          color: foreground,
          fontFeatures: AppText.tabular,
        ),
      ),
    );
  }
}
