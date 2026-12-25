import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/format.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../controllers/daily_controller.dart';

/// M14 Daily Challenge / Quick Play
/// (docs/design/mobile/m14_daily_challenge_quick_play).
class DailyView extends GetView<DailyController> {
  const DailyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TopBar(),
            Expanded(
              child: Obx(() {
                controller.progress; // rebuild when progress changes
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _DailyCard(controller: controller),
                    const SizedBox(height: 16),
                    _QuickPlayCard(controller: controller),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          Material(
            color: AppColors.surfaceContainerLowest,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.outlineVariant),
            ),
            child: IconButton(
              tooltip: 'Back to Home',
              onPressed: Get.back,
              icon: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Daily & Quick Play',
            style: AppText.headlineMd.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({required this.controller});

  final DailyController controller;

  @override
  Widget build(BuildContext context) {
    final streak = controller.streak;
    return GoldCard(
      raised: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 24), // room for the corner
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    controller.dateText,
                    style: AppText.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (streak > 0)
                  Pill.gold(
                    text: '$streak-day streak',
                    icon: Icons.local_fire_department,
                    iconColor: AppColors.primary,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Daily Challenge',
            style: AppText.headlineLg.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            'Same board for everyone today',
            style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _InfoBox(
                    label: 'Bonus',
                    value: '+${controller.bonus}',
                    gold: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoBox(
                    label: 'Best score today',
                    value: controller.bestTodayText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Play',
            icon: Icons.play_arrow_rounded,
            onPressed: () => showInfo(context, controller.playDaily()),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.label, required this.value, this.gold = false});

  final String label;
  final String value;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final foreground = gold ? AppColors.onGoldSurface : AppColors.onSurface;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: gold ? const Color(0x99FFEFCE) : AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: gold ? AppColors.accent : AppColors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppText.labelSm.copyWith(
              color: gold ? foreground : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.headlineMd.copyWith(
              color: foreground,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickPlayCard extends StatelessWidget {
  const _QuickPlayCard({required this.controller});

  final DailyController controller;

  @override
  Widget build(BuildContext context) {
    final canPlay = controller.canQuickPlay;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F3B2A1A),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.bolt, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Play',
                      style: AppText.headlineMd.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Random board from your learned words',
                      style: AppText.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      canPlay
                          ? '${plural(controller.poolSize, 'word')} in your pool'
                          : 'Clear a level first to learn some words',
                      style: AppText.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: AppText.tabular,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SecondaryButton(
            label: 'Play',
            icon: Icons.play_arrow_rounded,
            onPressed: canPlay
                ? () => showInfo(context, controller.playQuick())
                : null,
          ),
        ],
      ),
    );
  }
}
