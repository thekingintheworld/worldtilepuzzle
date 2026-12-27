import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/data/sample/sample_data.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/service/auth_service.dart';

import 'helpers.dart';

void main() {
  tearDown(Get.reset);

  group('demo player', () {
    setUp(putServices);

    testWidgets('identity card with rank and rank progress', (tester) async {
      await openScreen(tester, Routes.profile);

      expect(find.text('Demo Player'), findsOneWidget);
      expect(find.text('DP'), findsOneWidget);
      expect(find.text('+855 12 345 678'), findsOneWidget);
      // 9 words: Beginner, next rank at 12.
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('9 / 12'), findsOneWidget);
      expect(
        find.text('9 / 12 – 3 more words to the next rank'),
        findsOneWidget,
      );
    });

    testWidgets('stats', (tester) async {
      await openScreen(tester, Routes.profile);

      expect(find.text('18'), findsOneWidget); // total stars
      expect(find.text('9'), findsOneWidget); // words learned
      expect(find.text('x3'), findsOneWidget); // best combo
      expect(find.text('5 days'), findsOneWidget);
      expect(find.text('7 / 12'), findsOneWidget); // levels cleared
    });

    testWidgets('achievements: 3 of 7 earned', (tester) async {
      await openScreen(tester, Routes.profile);

      expect(find.text('3 of 7 earned'), findsOneWidget);
      for (final name in [
        'First 25 Words',
        'Word Collector',
        'Speed Matcher',
        'On Fire',
        'Flawless',
        'Every Day',
        'Star Master',
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
    });

    testWidgets('log out opens Login, logging in again keeps the progress', (
      tester,
    ) async {
      await openScreen(tester, Routes.profile);

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(Get.find<AuthService>().isGuest, isTrue);

      await tester.enterText(
        find.byKey(const ValueKey('field-Email or phone number')),
        demoPlayer.contact,
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-Password')),
        'secret1',
      );
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Demo Player'), findsOneWidget); // Home
      expect(
        find.text('18'),
        findsOneWidget,
        reason: 'same progress as before',
      );
    });
  });

  group('guest', () {
    setUp(() => putServices(guest: true));

    testWidgets('shows create account and log in', (tester) async {
      await openScreen(tester, Routes.profile);

      expect(find.text('Create an account to get a profile'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
    });
  });
}
