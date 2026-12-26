import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_bottom_nav.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../controllers/home_controller.dart';

/// M4 Home (user and guest).
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: const AppBottomNav(current: NavTab.home),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _TopBar(c: c),
              if (c.isGuest) ...[
                const SizedBox(height: 12),
                _GuestBanner(onLogIn: c.logIn),
              ],
              const SizedBox(height: 16),
              _ContinueCard(c: c),
              const SizedBox(height: 16),
              _MenuGrid(c: c),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.c});

  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.isGuest
                ? AppColors.surfaceContainer
                : AppColors.goldSurface,
            shape: BoxShape.circle,
            border: Border.all(
              color: c.isGuest ? AppColors.outlineVariant : AppColors.accent,
              width: 2,
            ),
          ),
          child: c.isGuest
              ? const Icon(Icons.person, color: AppColors.onSurfaceVariant)
              : Text(
                  c.initials,
                  style: AppText.titleMd.copyWith(color: AppColors.primary),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.name,
                style: AppText.titleMd.copyWith(color: AppColors.onSurface),
              ),
              Text(
                c.isGuest ? 'Not logged in' : c.rankName,
                style: AppText.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        c.isGuest
            ? Pill(
                key: const ValueKey('home-stars'),
                text: '${c.stars}',
                icon: Icons.star_rounded,
                iconColor: AppColors.outline,
              )
            : Pill.gold(
                key: const ValueKey('home-stars'),
                text: '${c.stars}',
                icon: Icons.star_rounded,
                iconColor: AppColors.accent,
              ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => showInfo(context, 'Settings: coming soon'),
          icon: const Icon(
            Icons.settings_outlined,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner({required this.onLogIn});

  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
    decoration: BoxDecoration(
      color: AppColors.goldSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.accent),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.info_outline,
          color: AppColors.onGoldSurface,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Playing as guest – log in to save your progress',
            style: AppText.bodyMd.copyWith(color: AppColors.onGoldSurface),
          ),
        ),
        TextButton(
          onPressed: onLogIn,
          child: Text(
            'Log in',
            style: AppText.labelLg.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    ),
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.c});

  final HomeController c;

  @override
  Widget build(BuildContext context) => GoldCard(
    raised: true,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONTINUE',
          style: AppText.labelSm.copyWith(
            color: AppColors.accent,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          c.currentTitle,
          style: AppText.headlineMd.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 2),
        Text(
          c.currentDetails,
          style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Play', icon: Icons.play_arrow, onPressed: c.play),
      ],
    ),
  );
}

class _MenuGrid extends StatelessWidget {
  const _MenuGrid({required this.c});

  final HomeController c;

  @override
  Widget build(BuildContext context) {
    final guest = c.isGuest;
    final cards = [
      _MenuCard(
        icon: Icons.grid_view_rounded,
        iconBackground: AppColors.primaryContainer,
        title: 'Levels',
        subtitle: '${c.stars} / ${c.totalStars} stars',
        onTap: c.openLevels,
      ),
      _MenuCard(
        icon: guest ? Icons.today : Icons.local_fire_department,
        iconBackground: AppColors.goldSurface,
        title: 'Daily Challenge',
        subtitle: guest ? '+50 bonus' : '+50 bonus today',
        badge: !guest && c.dailyStreak > 0
            ? '${c.dailyStreak}-day streak'
            : null,
        onTap: c.openDaily,
      ),
      _MenuCard(
        icon: Icons.bolt,
        iconBackground: AppColors.surfaceContainer,
        title: 'Quick Play',
        subtitle: 'Random board',
        onTap: c.quickPlay,
      ),
      _MenuCard(
        icon: Icons.emoji_events,
        iconBackground: AppColors.goldSurface,
        iconColor: AppColors.accent,
        title: 'Leaderboard',
        subtitle: 'Top players',
        onTap: () => showInfo(context, 'Leaderboard: coming soon'),
      ),
      _MenuCard(
        icon: Icons.menu_book,
        iconBackground: AppColors.successContainer,
        iconColor: AppColors.success,
        title: 'Vocabulary',
        subtitle: guest
            ? 'Log in to save'
            : '${c.wordsLearned} of ${c.totalWords} words',
        onTap: c.openVocabulary,
      ),
      _MenuCard(
        icon: Icons.person,
        iconBackground: AppColors.surfaceContainer,
        title: 'Profile',
        subtitle: guest ? 'Guest account' : 'Stats & badges',
        onTap: c.openProfile,
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[i]),
                const SizedBox(width: 12),
                Expanded(child: cards[i + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.iconBackground,
    this.iconColor = AppColors.primary,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceContainerLowest,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.outlineVariant),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, color: AppColors.outline),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: AppText.titleMd.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppText.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(height: 6),
              Pill.gold(text: badge!),
            ],
          ],
        ),
      ),
    ),
  );
}
