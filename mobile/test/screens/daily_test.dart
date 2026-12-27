import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/utils/format.dart';

import 'helpers.dart';

OutlinedButton quickPlayButton(WidgetTester tester) =>
    tester.widget<OutlinedButton>(find.byType(OutlinedButton));

void main() {
  tearDown(Get.reset);

  group('demo player', () {
    setUp(putServices);

    testWidgets('daily card: date, streak, bonus, best score', (tester) async {
      await openScreen(tester, Routes.daily);

      expect(find.text('Daily & Quick Play'), findsOneWidget);
      expect(find.text('December 26, 2026'), findsOneWidget);
      expect(find.text('5-day streak'), findsOneWidget);
      expect(find.text('+50'), findsOneWidget);
      expect(find.text('1,120'), findsOneWidget);
    });

    testWidgets('quick play uses the learned words', (tester) async {
      await openScreen(tester, Routes.daily);

      expect(find.text('9 words in your pool'), findsOneWidget);
      expect(quickPlayButton(tester).onPressed, isNotNull);

      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();
      expect(find.text('Hint (3)'), findsOneWidget, reason: 'Play screen');
      expect(find.text('0 / 6'), findsOneWidget);
      await leavePlay(tester);
    });

    testWidgets('Play opens the daily board', (tester) async {
      await openScreen(tester, Routes.daily);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('Daily Challenge'), findsWidgets);
      expect(find.text('0 / 10'), findsOneWidget);
      await leavePlay(tester);
    });
  });

  group('guest who has not played', () {
    setUp(() => putServices(guest: true));

    testWidgets('no streak, no score today, quick play disabled', (
      tester,
    ) async {
      await openScreen(tester, Routes.daily);

      expect(find.textContaining('streak'), findsNothing);
      expect(find.text('–'), findsOneWidget);
      expect(
        find.text('Clear a level first to learn some words'),
        findsOneWidget,
      );
      expect(quickPlayButton(tester).onPressed, isNull);
    });
  });

  group('format helpers', () {
    test('numbers and dates', () {
      expect(formatNumber(0), '0');
      expect(formatNumber(999), '999');
      expect(formatNumber(1120), '1,120');
      expect(formatNumber(1234567), '1,234,567');
      expect(formatNumber(-1500), '-1,500');
      expect(formatLongDate(DateTime(2026, 12, 16)), 'December 16, 2026');
      expect(plural(1, 'word'), '1 word');
      expect(plural(3, 'word'), '3 words');
    });
  });
}
