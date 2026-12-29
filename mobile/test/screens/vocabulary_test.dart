import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/data/content/words.dart';
import 'package:khmer_word_mahjong/app/data/sample/sample_data.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';

import 'helpers.dart';

/// One "matched N times" line per word card.
Finder wordCards() => find.textContaining('matched ');

void main() {
  tearDown(Get.reset);

  group('demo player', () {
    setUp(putServices);

    testWidgets('header shows words learned out of all words', (tester) async {
      await openScreen(tester, Routes.vocabulary);

      expect(
        find.text('My Words – 9 of ${bundledWords.length}'),
        findsOneWidget,
      );
      final percent = (9 * 100 / bundledWords.length).round();
      expect(find.text('$percent%'), findsOneWidget);
      expect(wordCards(), findsNWidgets(9));
    });

    testWidgets('a word card shows meaning, pieces and times matched', (
      tester,
    ) async {
      await openScreen(tester, Routes.vocabulary);

      expect(find.text('ប្រមូល'), findsOneWidget);
      expect(find.text('prɑ-mool'), findsOneWidget);
      expect(find.text('to collect, gather'), findsOneWidget);
      expect(find.text('ប្រ'), findsOneWidget);
      expect(find.text('មូល'), findsOneWidget);
      expect(find.text('matched 3 times'), findsWidgets);
      expect(find.text('matched 1 time'), findsWidgets);
      // A dependent piece is drawn with a dotted circle.
      expect(find.text('◌ាត់'), findsOneWidget);
    });

    testWidgets('search finds Khmer, romanization or English', (tester) async {
      await openScreen(tester, Routes.vocabulary);

      await tester.enterText(find.byType(TextField), 'book');
      await tester.pump();
      expect(wordCards(), findsOneWidget);
      expect(find.text('សៀវភៅ'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ឈើ');
      await tester.pump();
      expect(wordCards(), findsNWidgets(2)); // ផ្លែឈើ, ដើមឈើ

      await tester.enterText(find.byType(TextField), 'SAA');
      await tester.pump();
      expect(wordCards(), findsNWidgets(2)); // saa-laa, phea-saa

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('No words match your search.'), findsOneWidget);
    });

    testWidgets('filter chips: favourites and tiers', (tester) async {
      await openScreen(tester, Routes.vocabulary);

      await tester.tap(find.text('Favourites'));
      await tester.pump();
      expect(wordCards(), findsNWidgets(3));

      await tester.tap(find.text('Tier 2'));
      await tester.pump();
      expect(wordCards(), findsNWidgets(2)); // levels 5–8 words
      expect(find.text('វប្បធម៌'), findsOneWidget);
      expect(find.text('ដើមឈើ'), findsOneWidget);

      await tester.tap(find.text('All'));
      await tester.pump();
      expect(wordCards(), findsNWidgets(9));
    });

    testWidgets('the heart adds a word to favourites', (tester) async {
      await openScreen(tester, Routes.vocabulary);

      await tester.tap(find.byTooltip('Add ផ្លែឈើ to favourites'));
      await tester.pump();
      await tester.tap(find.text('Favourites'));
      await tester.pump();
      expect(wordCards(), findsNWidgets(4));
      expect(find.text('ផ្លែឈើ'), findsOneWidget);
    });
  });

  group('guest', () {
    setUp(() => putServices(guest: true));

    testWidgets('shows the log in card, then the words after log in', (
      tester,
    ) async {
      await openScreen(tester, Routes.vocabulary);

      expect(
        find.text('My Words – 0 of ${bundledWords.length}'),
        findsOneWidget,
      );
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('Log in to build your word collection'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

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
      expect(
        find.text('My Words – 9 of ${bundledWords.length}'),
        findsOneWidget,
        reason: 'back on Vocabulary',
      );
    });
  });
}
