import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../game/khmer.dart';
import '../../../game/scoring.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/format.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/ornaments.dart';
import '../../../widgets/tile_tips.dart';
import '../controllers/play_controller.dart';

// ---------------------------------------------------------------------------
// M7 match cards: slide up from the bottom for a moment.
// ---------------------------------------------------------------------------

class FeedbackCard extends StatelessWidget {
  const FeedbackCard({super.key, required this.feedback});

  final PlayFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final f = feedback;
    return switch (f.kind) {
      FeedbackKind.matched => _card(
        key: const ValueKey('feedback-matched'),
        border: AppColors.success,
        background: AppColors.surfaceContainerLowest,
        icon: Icons.check_circle,
        iconColor: AppColors.success,
        children: [
          Text(
            f.match!.word.word,
            style: AppText.displayLgMobile.copyWith(color: AppColors.primary),
          ),
          Text(
            '${f.match!.word.roman} · ${f.match!.word.meaning}',
            style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Pill(
                text: '+${f.match!.points}',
                background: AppColors.successContainer,
                foreground: AppColors.onSuccessContainer,
              ),
              if (f.match!.combo > 1)
                Pill.gold(
                  text: 'x${f.match!.combo}',
                  icon: Icons.local_fire_department,
                  iconColor: AppColors.primary,
                ),
              if (f.match!.clock)
                const Pill(
                  text: '+10 s',
                  background: AppColors.primaryContainer,
                  foreground: AppColors.onPrimaryContainer,
                  icon: Icons.schedule,
                ),
            ],
          ),
        ],
      ),
      FeedbackKind.invalid => _card(
        key: const ValueKey('feedback-invalid'),
        border: AppColors.error,
        background: AppColors.surfaceContainerLowest,
        icon: Icons.cancel,
        iconColor: AppColors.error,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PieceChip(f.pieces!.$1),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.add, color: AppColors.onSurfaceVariant),
              ),
              _PieceChip(f.pieces!.$2),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Not a word · −3 seconds',
            style: AppText.titleMd.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: 6),
          const Pill(
            text: 'Combo reset',
            background: AppColors.errorContainer,
            foreground: AppColors.onErrorContainer,
          ),
        ],
      ),
      FeedbackKind.neededElsewhere => _card(
        key: const ValueKey('feedback-elsewhere'),
        border: AppColors.accent,
        background: AppColors.goldSurface,
        icon: Icons.lightbulb,
        iconColor: AppColors.accent,
        children: [
          Text(
            'Needed elsewhere',
            style: AppText.titleMd.copyWith(color: AppColors.onGoldSurface),
          ),
          const SizedBox(height: 4),
          Text(
            "That's a real word! But these tiles are needed elsewhere. "
            'Try a different partner.',
            textAlign: TextAlign.center,
            style: AppText.bodyMd.copyWith(color: AppColors.onGoldSurface),
          ),
        ],
      ),
    };
  }

  Widget _card({
    required Key key,
    required Color border,
    required Color background,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) => Container(
    key: key,
    width: double.infinity,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: border, width: 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x293B2A1A),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 28),
        const SizedBox(height: 4),
        ...children,
      ],
    ),
  );
}

class _PieceChip extends StatelessWidget {
  const _PieceChip(this.piece);

  final String piece;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Text(
      display(piece),
      style: AppText.tileLg.copyWith(color: AppColors.onSurface),
    ),
  );
}

// ---------------------------------------------------------------------------
// Shared dialog frame for M8 and M10.
// ---------------------------------------------------------------------------

/// Dims and blurs the board behind a dialog.
class Scrim extends StatelessWidget {
  const Scrim({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: ColoredBox(
        color: AppColors.onSurface.withValues(alpha: 0.4),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Rounded ivory dialog with a gold border and Kbach corners.
class DialogFrame extends StatelessWidget {
  const DialogFrame({super.key, required this.child, this.maxWidth = 380});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final corner = AppColors.accent.withValues(alpha: 0.6);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.accent, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x333B2A1A),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            for (final (top, left) in const [
              (true, true),
              (true, false),
              (false, true),
              (false, false),
            ])
              Positioned(
                top: top ? 10 : null,
                bottom: top ? null : 10,
                left: left ? 10 : null,
                right: left ? null : 10,
                child: KbachCorner(
                  color: corner,
                  size: 28,
                  simple: true,
                  flipX: !left,
                  flipY: !top,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class IconCircle extends StatelessWidget {
  const IconCircle({
    super.key,
    required this.icon,
    this.background = AppColors.goldSurface,
    this.border = AppColors.accent,
    this.color = AppColors.primary,
  });

  final IconData icon;
  final Color background;
  final Color border;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      color: background,
      shape: BoxShape.circle,
      border: Border.all(color: border, width: 2),
    ),
    child: Icon(icon, size: 32, color: color),
  );
}

const _gap = SizedBox(height: 10);

// ---------------------------------------------------------------------------
// M8 Pause
// ---------------------------------------------------------------------------

class PauseDialog extends StatelessWidget {
  const PauseDialog({super.key, required this.c});

  final PlayController c;

  @override
  Widget build(BuildContext context) {
    return DialogFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const IconCircle(icon: Icons.pause),
          const SizedBox(height: 12),
          Text(
            'Paused',
            style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  c.title,
                  textAlign: TextAlign.center,
                  style: AppText.titleMd.copyWith(color: AppColors.onSurface),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Time left: ${formatClock(c.snap.value.timeLeftMs)}',
                      style: AppText.labelLg.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: AppText.tabular,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Resume',
            icon: Icons.play_arrow,
            onPressed: c.resume,
          ),
          _gap,
          SecondaryButton(
            label: 'Restart',
            icon: Icons.replay,
            onPressed: c.restart,
          ),
          _gap,
          SecondaryButton(
            label: 'Settings',
            icon: Icons.settings,
            onPressed: c.openSettings,
          ),
          _gap,
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: c.exitHome,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceContainerLow,
                foregroundColor: AppColors.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: const StadiumBorder(
                  side: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              icon: const Icon(Icons.home_outlined),
              label: Text('Exit to Home', style: AppText.labelLg),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// M16 first-time tip (the clock waits while it is open)
// ---------------------------------------------------------------------------

class TipDialog extends StatelessWidget {
  const TipDialog({super.key, required this.c, required this.tip});

  final PlayController c;
  final TileTip tip;

  @override
  Widget build(BuildContext context) => DialogFrame(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'New tile!',
          style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 16),
        TileTipCard(tip: tip),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Got it',
          icon: Icons.check,
          onPressed: c.dismissTip,
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// M10 No Moves / Time's Up
// ---------------------------------------------------------------------------

class _SavedNote extends StatelessWidget {
  const _SavedNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.successContainer.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const Icon(Icons.bookmark_added, color: AppColors.success),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Words you matched are still saved to your vocabulary',
            style: AppText.bodyMd.copyWith(color: AppColors.onSuccessContainer),
          ),
        ),
      ],
    ),
  );
}

class NoMovesDialog extends StatelessWidget {
  const NoMovesDialog({super.key, required this.c});

  final PlayController c;

  @override
  Widget build(BuildContext context) {
    final left = c.snap.value.shufflesLeft;
    return DialogFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const IconCircle(icon: Icons.shuffle),
          const SizedBox(height: 12),
          Text(
            'No Moves Left',
            style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'No open tiles can make a word',
            style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          const _SavedNote(),
          const SizedBox(height: 16),
          if (left > 0) ...[
            PrimaryButton(
              label: 'Shuffle ($left left)',
              icon: Icons.shuffle,
              onPressed: () {
                final error = c.shuffle();
                if (error != null) showInfo(context, error);
              },
            ),
            _gap,
            SecondaryButton(
              label: 'Retry',
              icon: Icons.replay,
              onPressed: c.restart,
            ),
          ] else
            PrimaryButton(
              label: 'Retry',
              icon: Icons.replay,
              onPressed: c.restart,
            ),
          _gap,
          TextButton.icon(
            onPressed: c.exitHome,
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            icon: const Icon(Icons.home_outlined),
            label: Text('Home', style: AppText.labelLg),
          ),
        ],
      ),
    );
  }
}

class TimesUpDialog extends StatelessWidget {
  const TimesUpDialog({super.key, required this.c});

  final PlayController c;

  @override
  Widget build(BuildContext context) {
    final words = c.snap.value.pairsDone;
    return DialogFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const IconCircle(
            icon: Icons.schedule,
            background: AppColors.errorContainer,
            border: AppColors.error,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          Text(
            "Time's Up",
            style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'The clock reached 00:00',
            style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Pill.gold(text: '${plural(words, 'word')} matched this round'),
          const SizedBox(height: 16),
          const _SavedNote(),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Retry',
            icon: Icons.replay,
            onPressed: c.restart,
          ),
          _gap,
          SecondaryButton(
            label: 'Home',
            icon: Icons.home_outlined,
            onPressed: c.exitHome,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// M9 Level Complete (full screen)
// ---------------------------------------------------------------------------

class LevelCompleteView extends StatelessWidget {
  const LevelCompleteView({super.key, required this.c});

  final PlayController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final s = c.snap.value;
    final stars = c.stars.value;
    final next = c.nextLevel;
    final result = e.result();

    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.surface,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: GoldCard(
              cornerLeft: true,
              raised: true,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              child: Column(
                children: [
                  if (c.missions.isNotEmpty) _Stars(stars: stars),
                  if (c.missions.isEmpty)
                    const IconCircle(icon: Icons.emoji_events),
                  const SizedBox(height: 8),
                  Text(
                    c.missions.isEmpty ? 'Board Cleared!' : 'Level Complete!',
                    style: AppText.headlineLg.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    c.title,
                    textAlign: TextAlign.center,
                    style: AppText.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Stat('Score', formatNumber(s.score)),
                      _Stat('Time used', formatClock(e.playedMs)),
                      _Stat('Words', '${s.pairsDone}'),
                    ],
                  ),
                  if (e.dailyBonusPoints > 0) ...[
                    const SizedBox(height: 8),
                    Pill.gold(
                      text: 'Daily bonus +${e.dailyBonusPoints}',
                      icon: Icons.local_fire_department,
                      iconColor: AppColors.primary,
                    ),
                  ],
                  if (c.missions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    for (final m in c.missions)
                      _MissionRow(
                        text: missionText(m),
                        done: isMissionDone(m, result),
                      ),
                  ],
                  if (e.review != null) ...[
                    const SizedBox(height: 16),
                    _Review(c: c),
                  ],
                  const SizedBox(height: 20),
                  if (next != null)
                    PrimaryButton(
                      label: 'Next Level',
                      icon: Icons.arrow_forward,
                      onPressed: c.playNext,
                    ),
                  if (next != null) _gap,
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'Replay',
                          icon: Icons.replay,
                          onPressed: c.restart,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryButton(
                          label: 'Home',
                          icon: Icons.home_outlined,
                          onPressed: c.exitHome,
                        ),
                      ),
                    ],
                  ),
                  if (c.isGuest) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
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
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Log in to keep your stars',
                              style: AppText.bodyMd.copyWith(
                                color: AppColors.onGoldSurface,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: c.openLogin,
                            child: Text(
                              'Log in',
                              style: AppText.labelLg.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (var i = 0; i < 3; i++)
        Padding(
          padding: EdgeInsets.only(bottom: i == 1 ? 12 : 0),
          child: Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            key: ValueKey('star-$i-${i < stars}'),
            size: i == 1 ? 64 : 48,
            color: i < stars ? AppColors.accent : AppColors.outlineVariant,
          ),
        ),
    ],
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppText.headlineMd.copyWith(
              color: AppColors.onSurface,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    ),
  );
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({required this.text, required this.done});

  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(
          done ? Icons.check_circle : Icons.cancel,
          color: done ? AppColors.success : AppColors.error,
          size: 22,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppText.bodyMd.copyWith(color: AppColors.onSurface),
          ),
        ),
      ],
    ),
  );
}

class _Review extends StatelessWidget {
  const _Review({required this.c});

  final PlayController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final q = e.review!;
    final answered = e.reviewCorrect != null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.goldSurface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'What does ',
                    children: [
                      TextSpan(
                        text: q.word.word,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: ' mean?'),
                    ],
                  ),
                  style: AppText.titleMd.copyWith(color: AppColors.onSurface),
                ),
              ),
              const Pill(
                text: '+100',
                background: AppColors.accent,
                foreground: AppColors.onAccent,
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3,
            children: [
              for (var i = 0; i < q.options.length; i++)
                _Answer(
                  text: q.options[i],
                  state: !answered
                      ? null
                      : i == q.correctIndex
                      ? true
                      : false,
                  onTap: answered ? null : () => c.answerReview(i),
                ),
            ],
          ),
          if (answered) ...[
            const SizedBox(height: 8),
            Text(
              e.reviewCorrect!
                  ? 'Correct! +100'
                  : 'Not quite: it means "${q.word.meaning}"',
              style: AppText.labelLg.copyWith(
                color: e.reviewCorrect! ? AppColors.success : AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({required this.text, required this.state, this.onTap});

  final String text;

  /// null = not answered, true = the right one, false = wrong.
  final bool? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      true => AppColors.successContainer,
      _ => AppColors.surfaceContainerLowest,
    };
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: state == true ? AppColors.success : AppColors.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.labelLg.copyWith(color: AppColors.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
