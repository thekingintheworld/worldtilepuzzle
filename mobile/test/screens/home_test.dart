import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khmer_word_mahjong/app/data/content/words.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';

import 'helpers.dart';

void main() {
  tearDown(Get.reset);

  group('logged in (demo player)', () {
    setUp(putServices);

    testWidgets('top bar, Continue card and menu', (tester) async {
      await openScreen(tester, Routes.home);

      expect(find.text('Demo Player'), findsOneWidget);
      expect(find.text('18'), findsOneWidget); // stars pill
      expect(find.text('Level 8: Culture & Arts'), findsOneWidget);
      expect(find.text('វប្បធម៌ និងសិល្បៈ · 12 word pairs'), findsOneWidget);
      expect(find.text('18 / 36 stars'), findsOneWidget);
      expect(find.text('5-day streak'), findsOneWidget);
      expect(find.text('+50 bonus today'), findsOneWidget);
      expect(find.text('9 of ${bundledWords.length} words'), findsOneWidget);
      expect(find.text('Stats & badges'), findsOneWidget);
      expect(
        find.text('Playing as guest – log in to save your progress'),
        findsNothing,
      );
    });

    testWidgets('Play opens the Continue level', (tester) async {
      await openScreen(tester, Routes.home);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(find.text('Level 8: Culture & Arts'), findsOneWidget);
      expect(find.text('Hint (3)'), findsOneWidget);
      await leavePlay(tester);
    });

    testWidgets('menu cards open their screens', (tester) async {
      await openScreen(tester, Routes.home);
      await tester.tap(find.text('Daily Challenge'));
      await tester.pumpAndSettle();
      expect(find.text('Quick Play'), findsWidgets); // Daily screen
      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Leaderboard'));
      await tester.pumpAndSettle();
      expect(find.text('Top 50'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('App language'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Levels').first);
      await tester.pumpAndSettle();
      expect(find.text('12 Khmer word stages'), findsOneWidget);
    });
  });

  group('guest', () {
    setUp(() => putServices(guest: true));

    testWidgets('guest banner, level 1, no stars', (tester) async {
      await openScreen(tester, Routes.home);

      expect(find.text('Guest'), findsOneWidget);
      expect(
        find.text('Playing as guest – log in to save your progress'),
        findsOneWidget,
      );
      expect(find.text('Level 1: Daily Greetings'), findsOneWidget);
      expect(
        find.text('ការសួរសុខទុក្ខប្រចាំថ្ងៃ · 4 word pairs'),
        findsOneWidget,
      );
      expect(find.text('0 / 36 stars'), findsOneWidget);
      expect(find.text('Log in to save'), findsOneWidget);
      expect(find.text('Guest account'), findsOneWidget);
    });

    testWidgets('Log in on the banner opens Login', (tester) async {
      await openScreen(tester, Routes.home);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });
}
