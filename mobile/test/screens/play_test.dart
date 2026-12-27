import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khmer_word_mahjong/app/game/engine.dart';
import 'package:khmer_word_mahjong/app/game/game_factory.dart';
import 'package:khmer_word_mahjong/app/game/random.dart';
import 'package:khmer_word_mahjong/app/modules/play/controllers/play_controller.dart';
import 'package:khmer_word_mahjong/app/modules/play/widgets/board_view.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/service/auth_service.dart';
import 'package:khmer_word_mahjong/app/service/content_service.dart';
import 'package:khmer_word_mahjong/app/service/progress_service.dart';
import 'package:khmer_word_mahjong/app/service/settings_service.dart';

import 'helpers.dart';

/// The Play screen with a fixed board and no real timer (tests tick it).
Future<PlayController> openPlay(
  WidgetTester tester, {
  PlayArgs args = const PlayArgs.level(1),
  bool guest = false,
}) async {
  putServices(guest: guest);
  final c = Get.put(
    PlayController(
      Get.find<ContentService>(),
      Get.find<ProgressService>(),
      Get.find<AuthService>(),
      args: args,
      runTimer: false,
      rng: Rng(42),
    ),
  );
  await openScreen(tester, Routes.play);
  return c;
}

Finder tileFinder(int id) => find.byKey(ValueKey('tile-$id'));

/// Taps the two tiles of a move that works.
Future<Move> playMove(WidgetTester tester, PlayController c) async {
  final move = c.engine.possibleMoves().first;
  await tester.tap(tileFinder(move.a));
  await tester.pump();
  await tester.tap(tileFinder(move.b));
  await tester.pump();
  return move;
}

/// Lets the M7 card go away (its timer is 1.6 s).
Future<void> waitFeedback(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  tearDown(Get.reset);

  testWidgets('HUD: title, clock, pairs, Hint and Shuffle', (tester) async {
    await openPlay(tester);
    expect(find.text('Level 1: Daily Greetings'), findsOneWidget);
    expect(find.text('ការសួរសុខទុក្ខប្រចាំថ្ងៃ'), findsOneWidget);
    expect(textOf(tester, 'clock'), '02:00');
    expect(textOf(tester, 'pairs'), '0 / 4');
    expect(find.text('Hint (3)'), findsOneWidget);
    expect(find.text('Shuffle (2)'), findsOneWidget);
    expect(find.byType(TileWidget), findsNWidgets(8));
  });

  testWidgets('a match shows the green card and removes both tiles', (
    tester,
  ) async {
    final c = await openPlay(tester);
    final move = await playMove(tester, c);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('feedback-matched')), findsOneWidget);
    expect(find.text(move.word.word), findsOneWidget);
    expect(find.text('+40'), findsOneWidget);
    expect(textOf(tester, 'pairs'), '1 / 4');
    expect(textOf(tester, 'score'), '40');
    expect(tileFinder(move.a), findsNothing);
    await waitFeedback(tester);
    expect(find.byKey(const ValueKey('feedback-matched')), findsNothing);
  });

  testWidgets('selecting a tile shows the "Selected" line', (tester) async {
    final c = await openPlay(tester);
    final move = c.engine.possibleMoves().first;
    await tester.tap(tileFinder(move.a));
    await tester.pump();
    expect(find.textContaining('Tap a matching tile'), findsOneWidget);
  });

  testWidgets('a wrong pair shows the red card and costs 3 seconds', (
    tester,
  ) async {
    final c = await openPlay(tester);
    final open = c.snap.value.tiles.where((t) => t.open).toList();
    final dict = Get.find<ContentService>().dictionary;
    // Two open tiles that do not make a word.
    (int, int)? wrong;
    for (var i = 0; i < open.length && wrong == null; i++) {
      for (var j = i + 1; j < open.length && wrong == null; j++) {
        if (dict.findWord(open[i].face, open[j].face) == null) {
          wrong = (open[i].id, open[j].id);
        }
      }
    }
    expect(wrong, isNotNull, reason: 'board 42 has a wrong pair');
    await tester.tap(tileFinder(wrong!.$1));
    await tester.pump();
    await tester.tap(tileFinder(wrong.$2));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Not a word · −3 seconds'), findsOneWidget);
    expect(find.text('Combo reset'), findsOneWidget);
    expect(textOf(tester, 'clock'), '01:57');
    await waitFeedback(tester);
  });

  testWidgets('hint lights up two tiles and the count goes down', (
    tester,
  ) async {
    final c = await openPlay(tester);
    await tester.tap(find.text('Hint (3)'));
    await tester.pump();
    expect(find.text('Hint (2)'), findsOneWidget);
    expect(c.snap.value.tiles.where((t) => t.hinted), hasLength(2));
  });

  testWidgets('pause stops the clock; Resume goes on', (tester) async {
    final c = await openPlay(tester);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Time left: 02:00'), findsOneWidget);

    c.tick(5000);
    await tester.pump();
    expect(c.engine.timeLeftMs, 120000);

    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsNothing);
    c.tick(1000);
    await tester.pump();
    expect(textOf(tester, 'clock'), '01:59');
  });

  testWidgets('the app going to the background pauses the game', (
    tester,
  ) async {
    final c = await openPlay(tester);
    c.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('clearing the board: Level Complete, stars, review, saved', (
    tester,
  ) async {
    final c = await openPlay(tester);
    while (c.engine.status == GameStatus.playing) {
      await playMove(tester, c);
    }
    await waitFeedback(tester);

    expect(find.text('Level Complete!'), findsOneWidget);
    expect(find.text('Finish with 50% time left'), findsOneWidget);
    expect(find.text('Finish without using a hint'), findsOneWidget);
    expect(find.text('Next Level'), findsOneWidget);
    expect(find.textContaining('What does'), findsOneWidget);
    expect(c.stars.value, 3);

    final progress = Get.find<ProgressService>().progress.value;
    expect(progress.starsOf(1), 3);
    expect(progress.levels[1]!.bestScore, c.engine.score);

    // Right answer: +100
    final q = c.engine.review!;
    final before = c.engine.score;
    await tester.tap(find.text(q.options[q.correctIndex]));
    await tester.pumpAndSettle();
    expect(find.text('Correct! +100'), findsOneWidget);
    expect(c.engine.score, before + 100);

    await tester.tap(find.text('Next Level'));
    await tester.pumpAndSettle();
    expect(find.text('Level 2: School & Study'), findsOneWidget);
    expect(textOf(tester, 'pairs'), '0 / 5');
  });

  testWidgets('a guest sees "Log in to keep your stars"', (tester) async {
    final c = await openPlay(tester, guest: true);
    while (c.engine.status == GameStatus.playing) {
      await playMove(tester, c);
    }
    await waitFeedback(tester);
    expect(find.text('Log in to keep your stars'), findsOneWidget);
  });

  testWidgets("Time's Up keeps the words; Retry starts a new board", (
    tester,
  ) async {
    final c = await openPlay(tester, guest: true);
    final move = await playMove(tester, c);
    c.tick(200000);
    await tester.pumpAndSettle();

    expect(find.text("Time's Up"), findsOneWidget);
    expect(find.text('1 word matched this round'), findsOneWidget);
    expect(
      Get.find<ProgressService>().progress.value.vocabulary.keys,
      [move.word.id],
      reason: 'words from a lost round are still saved',
    );

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text("Time's Up"), findsNothing);
    expect(textOf(tester, 'clock'), '02:00');
    expect(textOf(tester, 'pairs'), '0 / 4');
  });

  testWidgets('No Moves Left offers Shuffle, Retry and Home', (tester) async {
    final c = await openPlay(tester);
    c.engine.status = GameStatus.noMoves;
    c.tick(0);
    await tester.pumpAndSettle();

    expect(find.text('No Moves Left'), findsOneWidget);
    expect(find.text('Shuffle (2 left)'), findsOneWidget);
    await tester.tap(find.text('Shuffle (2 left)'));
    await tester.pumpAndSettle();
    expect(find.text('No Moves Left'), findsNothing);
    expect(find.text('Shuffle (1)'), findsOneWidget);
  });

  testWidgets('Exit to Home from the pause menu', (tester) async {
    await openPlay(tester);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit to Home'));
    await tester.pumpAndSettle();
    expect(find.text('CONTINUE'), findsOneWidget);
  });

  group('first-time special tile tips', () {
    Future<PlayController> openWithTips(WidgetTester tester, int level) async {
      putServices();
      final c = Get.put(
        PlayController(
          Get.find<ContentService>(),
          Get.find<ProgressService>(),
          Get.find<AuthService>(),
          args: PlayArgs.level(level),
          runTimer: false,
          rng: Rng(42),
          settings: Get.find<SettingsService>(),
        ),
      );
      await openScreen(tester, Routes.play);
      return c;
    }

    testWidgets('level 1 has no special tiles: no tip', (tester) async {
      final c = await openWithTips(tester, 1);
      expect(c.tip.value, isNull);
      expect(find.text('New tile!'), findsNothing);
    });

    testWidgets('level 6: gold, then clock; the clock waits', (tester) async {
      final c = await openWithTips(tester, 6);
      expect(find.text('New tile!'), findsOneWidget);
      expect(find.text('Gold tile – double points!'), findsOneWidget);
      c.tick(5000);
      expect(c.engine.timeLeftMs, 150000, reason: 'paused while the tip shows');

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Clock tile – +10 seconds!'), findsOneWidget);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('New tile!'), findsNothing);
      expect(c.engine.status, GameStatus.playing);
      expect(Get.find<SettingsService>().seenTips, {'gold', 'clock'});

      // Replay: tips are only shown the first time.
      c.restart();
      await tester.pumpAndSettle();
      expect(find.text('New tile!'), findsNothing);
    });

    testWidgets('Settings from the pause menu, back keeps it paused', (
      tester,
    ) async {
      final c = await openWithTips(tester, 1);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('App language'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();
      expect(find.text('Paused'), findsOneWidget);
      expect(c.engine.status, GameStatus.paused);
    });
  });

  testWidgets('Daily Challenge and Quick Play open their boards', (
    tester,
  ) async {
    await openPlay(tester, args: const PlayArgs.daily());
    expect(find.text('Daily Challenge'), findsOneWidget);
    expect(textOf(tester, 'pairs'), '0 / 10');
    await tester.pumpWidget(const SizedBox());
    Get.reset();

    await openPlay(tester, args: const PlayArgs.quick());
    expect(find.text('Quick Play'), findsOneWidget);
    expect(textOf(tester, 'pairs'), '0 / 6');
  });
}
