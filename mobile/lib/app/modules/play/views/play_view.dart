import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../game/engine.dart';
import '../../../game/khmer.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/format.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../controllers/play_controller.dart';
import '../widgets/board_view.dart';
import '../widgets/overlays.dart';

/// M6 Gameplay board. The overlays M7–M10 are drawn on top of it here,
/// not as separate routes (GAME_LOGIC.md Part 9.6).
class PlayView extends GetView<PlayController> {
  const PlayView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) c.pause();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: Obx(() {
          final s = c.snap.value;
          final feedback = c.feedback.value;
          return Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    _TopBar(c: c, s: s),
                    _Stats(s: s),
                    const SizedBox(height: 12),
                    Expanded(
                      child: BoardView(tiles: s.tiles, onTap: c.tapTile),
                    ),
                    SizedBox(
                      height: 44,
                      child: Center(child: _HintLine(s: s)),
                    ),
                    _BottomButtons(c: c, s: s),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 96,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, a) => SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(a),
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: feedback == null || s.isOver
                      ? const SizedBox.shrink()
                      : FeedbackCard(feedback: feedback),
                ),
              ),
              if (s.status == GameStatus.paused)
                c.tip.value != null
                    ? Scrim(
                        child: TipDialog(c: c, tip: c.tip.value!),
                      )
                    : Scrim(child: PauseDialog(c: c)),
              if (s.status == GameStatus.noMoves)
                Scrim(child: NoMovesDialog(c: c)),
              if (s.status == GameStatus.timeUp)
                Scrim(child: TimesUpDialog(c: c)),
              if (s.status == GameStatus.won) LevelCompleteView(c: c),
            ],
          );
        }),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.c, required this.s});

  final PlayController c;
  final GameSnapshot s;

  @override
  Widget build(BuildContext context) {
    final low = s.timeLeftMs <= 15000;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Material(
            color: AppColors.surfaceContainerLowest,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.outlineVariant),
            ),
            child: IconButton(
              tooltip: 'Pause',
              onPressed: c.pause,
              icon: const Icon(Icons.pause, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.titleMd.copyWith(color: AppColors.onSurface),
                ),
                if (c.subtitle.isNotEmpty)
                  Text(
                    c.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: low
                  ? AppColors.errorContainer
                  : AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: low ? AppColors.error : AppColors.accent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 18,
                  color: low ? AppColors.error : AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  formatClock(s.timeLeftMs),
                  key: const ValueKey('clock'),
                  style: AppText.titleMd.copyWith(
                    color: low ? AppColors.error : AppColors.onSurface,
                    fontFeatures: AppText.tabular,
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

class _Stats extends StatelessWidget {
  const _Stats({required this.s});

  final GameSnapshot s;

  @override
  Widget build(BuildContext context) {
    Widget stat(String label, String value, {Key? key}) => Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant),
          ),
          Text(
            value,
            key: key,
            style: AppText.titleMd.copyWith(
              color: AppColors.onSurface,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
    final divider = Container(
      width: 1,
      height: 28,
      color: AppColors.outlineVariant,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          stat('Score', formatNumber(s.score), key: const ValueKey('score')),
          divider,
          stat(
            'Pairs',
            '${s.pairsDone} / ${s.pairsTotal}',
            key: const ValueKey('pairs'),
          ),
          divider,
          Expanded(
            child: Center(
              child: s.combo > 1
                  ? Pill.gold(
                      text: 'x${s.combo}',
                      icon: Icons.local_fire_department,
                      iconColor: AppColors.primary,
                    )
                  : Text(
                      'Combo x1',
                      style: AppText.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HintLine extends StatelessWidget {
  const _HintLine({required this.s});

  final GameSnapshot s;

  @override
  Widget build(BuildContext context) {
    final face = s.selectedFace;
    if (face == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.goldSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.accent),
      ),
      child: Text.rich(
        TextSpan(
          text: 'Selected: ',
          children: [
            TextSpan(
              text: display(face),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const TextSpan(text: ' · Tap a matching tile'),
          ],
        ),
        style: AppText.labelLg.copyWith(color: AppColors.onGoldSurface),
      ),
    );
  }
}

class _BottomButtons extends StatelessWidget {
  const _BottomButtons({required this.c, required this.s});

  final PlayController c;
  final GameSnapshot s;

  @override
  Widget build(BuildContext context) {
    final playing = s.status == GameStatus.playing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: SecondaryButton(
              label: 'Hint (${s.hintsLeft})',
              icon: Icons.lightbulb_outline,
              onPressed: playing && s.hintsLeft > 0
                  ? () {
                      final error = c.hint();
                      if (error != null) showInfo(context, error);
                    }
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SecondaryButton(
              label: 'Shuffle (${s.shufflesLeft})',
              icon: Icons.shuffle,
              onPressed: playing && s.shufflesLeft > 0
                  ? () {
                      final error = c.shuffle();
                      if (error != null) showInfo(context, error);
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
