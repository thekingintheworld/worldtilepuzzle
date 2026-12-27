import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khmer_word_mahjong/app/modules/leaderboard/controllers/leaderboard_controller.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';

import 'helpers.dart';

void main() {
  tearDown(Get.reset);

  group('logged in (demo player: 18 stars, 7,220 pts)', () {
    setUp(putServices);

    testWidgets('podium, list and your own rank', (tester) async {
      await openScreen(tester, Routes.leaderboard);

      expect(find.text('Leaderboard'), findsOneWidget);
      expect(find.text('Top 50'), findsOneWidget);
      // podium
      expect(find.text('Chantha'), findsOneWidget);
      expect(find.text('14,250 pts'), findsOneWidget);
      expect(find.text('Bopha'), findsOneWidget);
      expect(find.text('Vanna'), findsOneWidget);
      // list from 4
      expect(find.text('Sokha'), findsOneWidget);
      expect(find.text('Demo Player (you)'), findsOneWidget);
      // pinned row: 19 stars (Sreypov) is #10, so 18 stars is #11
      final bar = find.byKey(const ValueKey('my-rank'));
      expect(
        find.descendant(of: bar, matching: find.text('Demo Player · #11')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.text('7,220 pts')),
        findsOneWidget,
      );
      expect(find.text('Log in to join the leaderboard'), findsNothing);
    });

    test('more stars first, then more points', () {
      final c = Get.put(
        LeaderboardController(Get.find(), Get.find(), others: const []),
      );
      expect(c.myRank, 1);
      expect(c.ranked.single.isYou, isTrue);
    });
  });

  group('guest', () {
    setUp(() => putServices(guest: true));

    testWidgets('not on the board; Log in opens Login', (tester) async {
      await openScreen(tester, Routes.leaderboard);

      expect(find.text('Log in to join the leaderboard'), findsOneWidget);
      expect(find.byKey(const ValueKey('my-rank')), findsNothing);
      expect(find.textContaining('(you)'), findsNothing);

      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });

  test('initials', () {
    expect(LeaderboardController.initials('Chantha'), 'CH');
    expect(LeaderboardController.initials('Demo Player'), 'DE');
  });
}
