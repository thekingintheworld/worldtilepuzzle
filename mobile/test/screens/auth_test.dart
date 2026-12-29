import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khmer_word_mahjong/app/data/content/words.dart';
import 'package:khmer_word_mahjong/app/data/sample/sample_data.dart';
import 'package:khmer_word_mahjong/app/game/progress.dart';
import 'package:khmer_word_mahjong/app/modules/auth/controllers/auth_form_controller.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/service/auth_service.dart';
import 'package:khmer_word_mahjong/app/service/progress_service.dart';

import 'helpers.dart';

Finder field(String label) => find.byKey(ValueKey('field-$label'));

void main() {
  group('rules', () {
    test('email or phone', () {
      expect(AuthRules.contact(''), isNotNull);
      expect(AuthRules.contact('sokha@email.com'), isNull);
      expect(AuthRules.contact('sokha@email'), isNotNull);
      expect(AuthRules.contact('012 345 678'), isNull);
      expect(AuthRules.contact('+855 12 345 678'), isNull);
      expect(AuthRules.contact('1234'), isNotNull);
      expect(AuthRules.contact('hello'), isNotNull);
    });

    test('password and confirm', () {
      expect(AuthRules.password(''), 'Enter your password');
      expect(AuthRules.password('12345'), 'At least 6 characters');
      expect(AuthRules.password('123456'), isNull);
      expect(AuthRules.confirm('abcdef', 'abcdeg'), 'Passwords do not match');
      expect(AuthRules.confirm('abcdef', 'abcdef'), isNull);
    });

    test('names from contacts', () {
      expect(AuthService.nameFrom('sokha@email.com'), 'Sokha');
      expect(AuthService.nameFrom('012 345 678'), 'Player 678');
    });
  });

  group('Login', () {
    setUp(() => putServices(guest: true));
    tearDown(Get.reset);

    testWidgets('empty fields show errors', (tester) async {
      await openScreen(tester, Routes.login);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email or phone number'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);
      expect(Get.find<AuthService>().isGuest, isTrue);
    });

    testWidgets('show / hide password', (tester) async {
      await openScreen(tester, Routes.login);
      TextField password() => tester.widget<TextField>(field('Password'));
      expect(password().obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(password().obscureText, isFalse);
    });

    testWidgets('a good email logs in and opens Home', (tester) async {
      await openScreen(tester, Routes.login);
      await tester.enterText(field('Email or phone number'), 'sokha@email.com');
      await tester.enterText(field('Password'), 'secret1');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Sokha'), findsOneWidget);
      expect(find.text('CONTINUE'), findsOneWidget);
    });

    testWidgets('Play as guest opens Home as a guest', (tester) async {
      await openScreen(tester, Routes.login);
      await tester.tap(find.text('Play as guest'));
      await tester.pumpAndSettle();
      expect(find.text('Guest'), findsOneWidget);
    });

    testWidgets('Create an account ↔ I already have an account', (
      tester,
    ) async {
      await openScreen(tester, Routes.login);
      await tester.tap(find.text('Create an account'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm password'), findsOneWidget);
      await tester.tap(find.text('I already have an account'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });

  group('Register', () {
    setUp(() => putServices(guest: true));
    tearDown(Get.reset);

    testWidgets('passwords must match', (tester) async {
      await openScreen(tester, Routes.register);
      expect(
        find.text(
          'Your current guest progress will be saved to your new account.',
        ),
        findsOneWidget,
      );
      await tester.enterText(field('Email or phone number'), '012 345 679');
      await tester.enterText(field('Password'), 'secret1');
      await tester.enterText(field('Confirm password'), 'secret2');
      await tester.tap(find.text('Create account').last);
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(Get.find<AuthService>().isGuest, isTrue);
    });

    testWidgets('the guest progress moves into the new account', (
      tester,
    ) async {
      final progress = Get.find<ProgressService>();
      progress.recordRound(
        wordIds: [bundledWords.first.id],
        won: true,
        level: 1,
        stars: 2,
        score: 300,
      );
      await openScreen(tester, Routes.register);
      await tester.enterText(field('Email or phone number'), 'dara@email.com');
      await tester.enterText(field('Password'), 'secret1');
      await tester.enterText(field('Confirm password'), 'secret1');
      await tester.tap(find.text('Create account').last);
      await tester.pumpAndSettle();

      expect(find.text('Dara'), findsOneWidget);
      final p = progress.progress.value;
      expect(p.starsOf(1), 2);
      expect(p.wordsLearned, 1);

      Get.find<AuthService>().logOut();
      expect(progress.progress.value.totalStars, 0, reason: 'fresh guest');
      expect(identical(progress.progress.value, PlayerProgress.empty), isTrue);
    });
  });

  test('the demo number logs in as the demo player', () {
    final auth = AuthService()..logIn(demoPlayer.contact);
    expect(auth.user.value, demoPlayer);
  });
}
