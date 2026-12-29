// Checks the bundled content: levels 1–12 and the word list.

import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/data/content/layouts.dart';
import 'package:khmer_word_mahjong/app/data/content/levels.dart';
import 'package:khmer_word_mahjong/app/data/content/words.dart';
import 'package:khmer_word_mahjong/app/data/sample/sample_data.dart';
import 'package:khmer_word_mahjong/app/game/dictionary.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';

void main() {
  group('levels', () {
    test('12 levels, numbered 1 to 12, 4 per group', () {
      expect(bundledLevels.map((l) => l.level), [
        for (var i = 1; i <= 12; i++) i,
      ]);
      for (final group in LevelGroup.values) {
        expect(
          bundledLevels.where((l) => l.group == group),
          hasLength(4),
          reason: group.name,
        );
      }
    });

    test('each level has 2 missions', () {
      for (final l in bundledLevels) {
        expect(l.missions, hasLength(2), reason: 'level ${l.level}');
      }
    });

    test('level 1 is open, each later level needs the one before', () {
      expect(bundledLevels.first.unlockAfterLevel, isNull);
      for (final l in bundledLevels.skip(1)) {
        expect(l.unlockAfterLevel, l.level - 1, reason: 'level ${l.level}');
      }
    });

    test('only levels 9–12 need 30 stars', () {
      for (final l in bundledLevels) {
        expect(l.minStars, l.level >= 9 ? 30 : 0, reason: 'level ${l.level}');
      }
    });

    test('every layout exists and the special tiles fit on it', () {
      for (final l in bundledLevels) {
        expect(l.layouts, isNotEmpty, reason: 'level ${l.level}');
        for (final id in l.layouts) {
          final layout = layoutsById[id];
          expect(layout, isNotNull, reason: 'level ${l.level}: $id');
          expect(
            l.specials.total,
            lessThanOrEqualTo(layout!.slots.length),
            reason: 'level ${l.level}: $id',
          );
        }
      }
    });

    test('a level\'s layouts all have the same number of pairs', () {
      for (final l in bundledLevels) {
        final sizes = l.layouts
            .map((id) => layoutsById[id]!.slots.length)
            .toSet();
        expect(sizes, hasLength(1), reason: 'level ${l.level}');
      }
    });

    test('gold missions have enough gold tiles', () {
      for (final l in bundledLevels) {
        for (final m in l.missions.whereType<GoldMatchesMission>()) {
          expect(
            l.specials.gold,
            greaterThanOrEqualTo(m.count),
            reason: 'level ${l.level}',
          );
        }
      }
    });

    test('special tiles start where GAME_LOGIC Part 5 says', () {
      int firstWith(bool Function(LevelConfig) has) =>
          bundledLevels.firstWhere(has).level;
      expect(firstWith((l) => l.specials.gold > 0), 5);
      expect(firstWith((l) => l.specials.clock > 0), 6);
      expect(firstWith((l) => l.specials.ice > 0), 7);
      expect(firstWith((l) => l.fog), 10);
    });
  });

  group('words', () {
    final ids = bundledWords.map((w) => w.id).toSet();

    test('pass the word checks (pieces join into the word, ids unique)', () {
      expect(validateWords(bundledWords), isEmpty);
    });

    test('about 200 words, ids w001, w002... in order', () {
      expect(bundledWords.length, greaterThanOrEqualTo(200));
      for (var i = 0; i < bundledWords.length; i++) {
        expect(bundledWords[i].id, 'w${'${i + 1}'.padLeft(3, '0')}');
      }
    });

    test('meanings and romanization are filled in', () {
      for (final w in bundledWords) {
        expect(w.meaning.trim(), isNotEmpty, reason: w.id);
        expect(w.roman.trim(), isNotEmpty, reason: w.id);
      }
    });

    test('every level has its own words, more than its board needs', () {
      final used = <String>{};
      for (final l in bundledLevels) {
        final pairs = layoutsById[l.layouts.first]!.pairs;
        expect(l.words.length, greaterThan(pairs), reason: 'level ${l.level}');
        for (final id in l.words) {
          expect(ids, contains(id), reason: 'level ${l.level}');
          expect(used.add(id), isTrue, reason: '$id is in two levels');
        }
      }
      expect(used, ids, reason: 'every word is in a level');
    });

    test('the tier follows the level group', () {
      final byId = {for (final w in bundledWords) w.id: w};
      for (final l in bundledLevels) {
        final tier = l.group.index + 1;
        for (final id in l.words) {
          expect(byId[id]!.tier, tier, reason: '$id in level ${l.level}');
        }
      }
    });

    test('the demo progress only uses words that exist', () {
      final progress = demoProgress(DateTime(2026, 12, 26));
      expect(ids, containsAll(progress.vocabulary.keys));
    });

    test(
      'the demo progress matches the M5 design (18 stars, level 8 next)',
      () {
        final progress = demoProgress(DateTime(2026, 12, 26));
        expect(progress.totalStars, 18);
        expect(progress.isCleared(7), isTrue);
        expect(progress.isCleared(8), isFalse);
      },
    );
  });
}
