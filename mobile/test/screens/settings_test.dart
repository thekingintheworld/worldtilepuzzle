import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/service/auth_service.dart';
import 'package:khmer_word_mahjong/app/service/settings_service.dart';

import 'helpers.dart';

void main() {
  tearDown(Get.reset);

  group('logged in', () {
    setUp(putServices);

    testWidgets('all sections and the account', (tester) async {
      await openScreen(tester, Routes.settings);

      for (final text in [
        'Settings',
        'App language',
        'English',
        'ខ្មែរ',
        'Music',
        'Sound effects',
        'Vibration',
        'Large Khmer text',
        'High contrast',
        'Demo Player',
        '+855 12 345 678',
        'Signed in',
        'Log out',
        'How to Play',
        'Version 1.0',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('switches and language change the settings', (tester) async {
      await openScreen(tester, Routes.settings);
      final s = Get.find<SettingsService>();

      expect(s.music.value, isTrue);
      await tester.tap(find.text('Music'));
      await tester.pump();
      expect(s.music.value, isFalse);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);

      await tester.tap(find.text('Large Khmer text'));
      await tester.pump();
      expect(s.largeKhmerText.value, isTrue);

      await tester.tap(find.text('ខ្មែរ'));
      await tester.pump();
      expect(s.language.value, 'km');
    });

    testWidgets('Log out opens Login', (tester) async {
      await openScreen(tester, Routes.settings);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(Get.find<AuthService>().isGuest, isTrue);
    });

    testWidgets('How to Play opens the rules and tips', (tester) async {
      await openScreen(tester, Routes.settings);
      await tester.tap(find.text('How to Play'));
      await tester.pumpAndSettle();

      expect(find.text('1. Match two pieces into a word'), findsOneWidget);
      expect(find.text('2. Open vs. locked tiles'), findsOneWidget);
      expect(find.text('3. Dotted circle ◌ pieces'), findsOneWidget);
      expect(find.text('Special Tile Tips'), findsOneWidget);
      expect(find.text('Gold tile – double points!'), findsOneWidget);
      expect(find.text('Clock tile – +10 seconds!'), findsOneWidget);
      expect(find.text('Ice tile – melts after 2 matches!'), findsOneWidget);
      expect(find.text('Fog – tiles show ? until they open'), findsOneWidget);

      await tester.tap(find.byTooltip('Back to Settings'));
      await tester.pumpAndSettle();
      expect(find.text('App language'), findsOneWidget);
    });
  });

  testWidgets('guest: Log in instead of Log out', (tester) async {
    putServices(guest: true);
    await openScreen(tester, Routes.settings);
    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Not signed in'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
