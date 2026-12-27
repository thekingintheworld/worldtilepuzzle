import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../game/progress.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_bottom_nav.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../controllers/profile_controller.dart';

/// M12 Profile, user and guest versions
/// (docs/design/mobile/m12_profile, m12_profile_guest).
class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: const AppBottomNav(current: NavTab.profile),
      body: SafeArea(
        bottom: false,
        child: Obx(
          () => controller.isGuest
              ? _GuestBody(controller: controller)
              : _UserBody(controller: controller),
        ),
      ),
    );
  }
}

class _GuestBody extends StatelessWidget {
  const _GuestBody({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: GuestPromptCard(
          icon: Icons.person_outline,
          title: 'Create an account to get a profile',
          message:
              'Track your stars, rank, achievements, and daily streak '
              'across devices.',
          buttons: [
            PrimaryButton(
              label: 'Create account',
              onPressed: controller.register,
            ),
            SecondaryButton(label: 'Log in', onPressed: controller.logIn),
          ],
        ),
      ),
    );
  }
}

class _UserBody extends StatelessWidget {
  const _UserBody({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) => Obx(() => _list());

  Widget _list() {
    final progress = controller.progress;
    final bestCombo = progress.bestCombo;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _IdentityCard(controller: controller),
        const SizedBox(height: 16),
        _sectionTitle('Your Stats'),
        const SizedBox(height: 8),
        _EqualRow(
          children: [
            _StatTile(
              icon: Icons.star_rounded,
              iconColor: AppColors.accent,
              value: '${progress.totalStars}',
              label: 'Total stars',
            ),
            _StatTile(
              icon: Icons.menu_book_outlined,
              iconColor: AppColors.primary,
              value: '${progress.wordsLearned}',
              label: 'Words learned',
            ),
            _StatTile(
              icon: Icons.bolt,
              iconColor: AppColors.accent,
              value: bestCombo == 0 ? '–' : 'x$bestCombo',
              label: 'Best combo',
            ),
          ],
        ),
        const SizedBox(height: 8),
        _EqualRow(
          children: [
            _WideStatTile(
              icon: Icons.local_fire_department,
              iconColor: AppColors.primary,
              iconBackground: AppColors.goldSurface,
              value: controller.dailyStreak == 1
                  ? '1 day'
                  : '${controller.dailyStreak} days',
              label: 'Daily streak',
            ),
            _WideStatTile(
              icon: Icons.check_circle_outline,
              iconColor: AppColors.onPrimaryContainer,
              iconBackground: AppColors.primaryContainer,
              value: '${progress.levelsCleared} / ${controller.levelCount}',
              label: 'Levels cleared',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _sectionTitle('Achievements')),
            Text(
              '${controller.earnedCount} of ${controller.achievements.length} earned',
              style: AppText.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
                fontFeatures: AppText.tabular,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _AchievementGrid(controller: controller),
        const SizedBox(height: 20),
        SecondaryButton(
          label: 'Log out',
          icon: Icons.logout,
          onPressed: controller.logOut,
        ),
      ],
    );
  }

  static Widget _sectionTitle(String text) =>
      Text(text, style: AppText.titleMd.copyWith(color: AppColors.onSurface));
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final player = controller.player!;
    return GoldCard(
      cornerColor: const Color(0x80C9A227), // accent / 50%
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.goldSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 2),
                ),
                child: Text(
                  controller.initials,
                  style: AppText.headlineMd.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.name,
                      style: AppText.headlineLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      player.contact,
                      style: AppText.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: AppText.tabular,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Pill.gold(
                      text: controller.rank.name,
                      icon: Icons.workspace_premium,
                      iconColor: AppColors.accent,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0x99D4C5AE)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Rank progress',
                  style: AppText.labelSm.copyWith(color: AppColors.onSurface),
                ),
              ),
              if (controller.nextRankAt case final next?)
                Text(
                  '${controller.progress.wordsLearned} / $next',
                  style: AppText.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontFeatures: AppText.tabular,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GoldProgressBar(
            value: controller.rankBar,
            label: controller.rankText,
          ),
          const SizedBox(height: 4),
          Text(
            controller.rankText,
            style: AppText.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of tiles that all get the same width and height.
class _EqualRow extends StatelessWidget {
  const _EqualRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

BoxDecoration _tileBox({
  Color color = AppColors.surfaceContainerLowest,
  Color border = AppColors.outlineVariant,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: border),
);

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _tileBox(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.headlineMd.copyWith(
              color: AppColors.onSurface,
              fontFeatures: AppText.tabular,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _WideStatTile extends StatelessWidget {
  const _WideStatTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _tileBox(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: AppText.headlineMd.copyWith(
                    color: AppColors.onSurface,
                    fontFeatures: AppText.tabular,
                  ),
                ),
                Text(
                  label,
                  style: AppText.labelSm.copyWith(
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
}

class _AchievementGrid extends StatelessWidget {
  const _AchievementGrid({required this.controller});

  final ProfileController controller;

  static const _icons = {
    'first25Words': Icons.auto_stories,
    'wordCollector': Icons.collections_bookmark,
    'speedMatcher': Icons.speed,
    'onFire': Icons.local_fire_department,
    'flawless': Icons.verified,
    'everyDay': Icons.calendar_today,
    'starMaster': Icons.star_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final list = controller.achievements;
    const columns = 3;
    return Column(
      children: [
        for (var start = 0; start < list.length; start += columns) ...[
          if (start > 0) const SizedBox(height: 8),
          _EqualRow(
            children: [
              for (var i = start; i < start + columns; i++)
                if (i < list.length)
                  _AchievementTile(
                    achievement: list[i],
                    icon: _icons[list[i].id] ?? Icons.emoji_events,
                    earned: controller.isEarned(list[i]),
                  )
                else
                  const SizedBox.shrink(),
            ],
          ),
        ],
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.achievement,
    required this.icon,
    required this.earned,
  });

  final Achievement achievement;
  final IconData icon;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: achievement.description,
      child: Semantics(
        label:
            '${achievement.name}, ${earned ? 'earned' : 'locked'}. '
            '${achievement.description}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: earned
              ? _tileBox(color: AppColors.goldSurface, border: AppColors.accent)
              : _tileBox(color: const Color(0x99DDD5C7)), // locked / 60%
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: earned ? AppColors.accent : AppColors.lockedSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  earned ? icon : Icons.lock_outline,
                  size: 20,
                  color: earned
                      ? AppColors.onAccent
                      : AppColors.onLockedSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                achievement.name,
                textAlign: TextAlign.center,
                style: AppText.labelSm.copyWith(
                  color: earned
                      ? AppColors.onGoldSurface
                      : AppColors.onLockedSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
