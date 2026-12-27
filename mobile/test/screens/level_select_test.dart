import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/routes/app_pages.dart';

import 'helpers.dart';

void main() {
  tearDown(Get.reset);

  group('demo player (same as the M5 design)', () {
    setUp(putServices);

    testWidgets('shows total stars and the 3 groups', (tester) async {
      await openScreen(tester, Routes.levels);

      expect(find.text('Levels'), findsWidgets); // title + nav tab
      expect(find.text('12 Khmer word stages'), findsOneWidget);
      expect(find.text('18 / 36'), findsOneWidget);
      expect(find.text('Beginner (1–4)'), findsOneWidget);
      expect(find.text('12 / 12 ★'), findsOneWidget);
      expect(find.text('Intermediate (5–8)'), findsOneWidget);
      expect(find.text('6 / 12 ★'), findsOneWidget);
      expect(find.text('Advanced (9–12)'), findsOneWidget);
    });

    testWidgets('level 8 is current, 9–12 need 30 stars', (tester) async {
      await openScreen(tester, Routes.levels);

      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Culture & Arts'), findsOneWidget);
      // 1 on the Advanced group + 1 on each of its 4 cards.
      expect(find.text('Needs 30 ★'), findsNWidgets(5));
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(4));
    });

    testWidgets('cards show the 2 mission chips', (tester) async {
      await openScreen(tester, Routes.levels);

      expect(find.text('Daily Greetings'), findsOneWidget);
      expect(find.text('No hints'), findsWidgets);
      expect(find.text('≤2 wrong pairs'), findsWidgets);
      expect(find.text('2 gold matches'), findsWidgets);
    });

    testWidgets('tapping a locked level says why', (tester) async {
      await openScreen(tester, Routes.levels);

      await tester.tap(find.text('Literature I'));
      await tester.pump();
      expect(snackText(tester), 'Level 9 is locked: you need 30 ★ in total');
    });

    testWidgets('tapping an open level opens the Play screen', (tester) async {
      await openScreen(tester, Routes.levels);

      await tester.tap(find.text('Culture & Arts'));
      await tester.pumpAndSettle();
      expect(find.text('Level 8: Culture & Arts'), findsOneWidget);
      expect(find.text('0 / 12'), findsOneWidget);
      await leavePlay(tester);
    });

    testWidgets('bottom nav opens Vocabulary', (tester) async {
      await openScreen(tester, Routes.levels);

      await tester.tap(find.text('Vocabulary'));
      await tester.pumpAndSettle();
      expect(find.textContaining('My Words'), findsOneWidget);
    });
  });

  group('guest who has not played', () {
    setUp(() => putServices(guest: true));

    testWidgets('only level 1 is open', (tester) async {
      await openScreen(tester, Routes.levels);

      expect(find.text('0 / 36'), findsOneWidget);
      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Clear level 1'), findsOneWidget);
      // Intermediate is locked as a group.
      expect(find.text('Clear level 4'), findsNWidgets(2));
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(11));
    });
  });
}
