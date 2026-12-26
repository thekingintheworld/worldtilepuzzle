import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/sample/sample_leaderboard.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/format.dart';
import '../../../widgets/back_top_bar.dart';
import '../controllers/leaderboard_controller.dart';

/// M13 Leaderboard (user and guest).
class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Obx(() {
          final ranked = c.ranked;
          final rest = ranked.length > 3
              ? ranked.sublist(3)
              : const <LeaderboardEntry>[];
          return Column(
            children: [
              BackTopBar(
                title: 'Leaderboard',
                icon: Icons.emoji_events,
                backTooltip: 'Back to Home',
                trailing: Text(
                  'Top ${LeaderboardController.top}',
                  style: AppText.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  children: [
                    if (ranked.length >= 3) _Podium(top3: ranked.sublist(0, 3)),
                    const SizedBox(height: 20),
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < rest.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: Color(0x99D4C5AE),
                              ),
                            _Row(rank: i + 4, entry: rest[i]),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              c.isGuest ? _GuestBar(onLogIn: c.logIn) : _MyBar(c: c),
            ],
          );
        }),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.name,
    required this.size,
    this.background = AppColors.surfaceContainer,
    this.border,
    this.color = AppColors.onSurface,
  });

  final String name;
  final double size;
  final Color background;
  final Color? border;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: background,
      shape: BoxShape.circle,
      border: border == null ? null : Border.all(color: border!, width: 2),
    ),
    child: Text(
      LeaderboardController.initials(name),
      style: TextStyle(
        fontSize: size * 0.34,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

class _Stars extends StatelessWidget {
  const _Stars(this.stars, {this.color = AppColors.onSurfaceVariant});

  final int stars;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
      const SizedBox(width: 2),
      Text(
        '$stars',
        style: AppText.labelSm.copyWith(
          color: color,
          fontFeatures: AppText.tabular,
        ),
      ),
    ],
  );
}

class _Podium extends StatelessWidget {
  const _Podium({required this.top3});

  final List<LeaderboardEntry> top3;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(child: _PodiumCard(rank: 2, entry: top3[1])),
      const SizedBox(width: 8),
      Expanded(child: _PodiumCard(rank: 1, entry: top3[0])),
      const SizedBox(width: 8),
      Expanded(child: _PodiumCard(rank: 3, entry: top3[2])),
    ],
  );
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final first = rank == 1;
    final onCard = first ? AppColors.onGoldSurface : AppColors.onSurface;
    return Container(
      padding: EdgeInsets.all(first ? 14 : 10),
      decoration: BoxDecoration(
        color: first ? AppColors.goldSurface : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: first
              ? AppColors.accent
              : rank == 2
              ? AppColors.outline
              : AppColors.outlineVariant,
          width: first ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF3B2A1A,
            ).withValues(alpha: first ? 0.1 : 0.06),
            offset: Offset(0, first ? 4 : 1),
            blurRadius: first ? 10 : 3,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: first ? 28 : 24,
            height: first ? 28 : 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: first
                  ? AppColors.accent
                  : rank == 2
                  ? AppColors.surfaceContainer
                  : AppColors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$rank',
              style: AppText.labelSm.copyWith(
                color: first ? AppColors.onAccent : AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _Avatar(
            name: entry.name,
            size: first ? 56 : 48,
            background: first
                ? AppColors.surfaceContainerLowest
                : rank == 2
                ? AppColors.surfaceContainerHigh
                : AppColors.surfaceContainer,
            border: first
                ? AppColors.accent
                : rank == 2
                ? AppColors.outline
                : AppColors.outlineVariant,
            color: first ? AppColors.primary : AppColors.onSurface,
          ),
          const SizedBox(height: 6),
          Text(
            entry.isYou ? '${entry.name} (you)' : entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (first ? AppText.titleMd : AppText.labelLg).copyWith(
              color: onCard,
            ),
          ),
          const SizedBox(height: 2),
          _Stars(
            entry.stars,
            color: first ? onCard : AppColors.onSurfaceVariant,
          ),
          const SizedBox(height: 2),
          Text(
            '${formatNumber(entry.points)} pts',
            style: (first ? AppText.labelLg : AppText.labelSm).copyWith(
              color: onCard,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final you = entry.isYou;
    return Container(
      color: you ? AppColors.goldSurface : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              style: AppText.labelLg.copyWith(
                color: AppColors.onSurfaceVariant,
                fontFeatures: AppText.tabular,
              ),
            ),
          ),
          _Avatar(
            name: entry.name,
            size: 36,
            border: you ? AppColors.accent : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              you ? '${entry.name} (you)' : entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.titleMd.copyWith(color: AppColors.onSurface),
            ),
          ),
          _Stars(entry.stars),
          const SizedBox(width: 14),
          Text(
            '${formatNumber(entry.points)} pts',
            style: AppText.labelLg.copyWith(
              color: AppColors.onSurface,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pinned at the bottom: the player's own rank.
class _MyBar extends StatelessWidget {
  const _MyBar({required this.c});

  final LeaderboardController c;

  @override
  Widget build(BuildContext context) {
    final me = c.me!;
    return Container(
      key: const ValueKey('my-rank'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.goldSurface,
        border: Border(top: BorderSide(color: AppColors.accent, width: 2)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A3B2A1A),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _Avatar(
            name: me.name,
            size: 40,
            background: AppColors.surfaceContainerLowest,
            border: AppColors.accent,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${me.name} · #${c.myRank}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.titleMd.copyWith(
                    color: AppColors.onGoldSurface,
                  ),
                ),
                Text(
                  'You · ${c.rankName}',
                  style: AppText.labelSm.copyWith(
                    color: AppColors.onGoldSurface.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.star_rounded, color: AppColors.accent),
          Text(
            '${me.stars}',
            style: AppText.labelLg.copyWith(
              color: AppColors.onGoldSurface,
              fontFeatures: AppText.tabular,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '${formatNumber(me.points)} pts',
            style: AppText.headlineMd.copyWith(
              color: AppColors.primary,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestBar extends StatelessWidget {
  const _GuestBar({required this.onLogIn});

  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: const BoxDecoration(
      color: AppColors.goldSurface,
      border: Border(top: BorderSide(color: AppColors.accent, width: 2)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Log in to join the leaderboard',
            style: AppText.labelLg.copyWith(color: AppColors.onGoldSurface),
          ),
        ),
        FilledButton(
          onPressed: onLogIn,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            shape: const StadiumBorder(),
          ),
          child: Text('Log in', style: AppText.labelLg),
        ),
      ],
    ),
  );
}
