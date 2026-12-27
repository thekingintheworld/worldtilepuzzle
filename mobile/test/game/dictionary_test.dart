import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/game/dictionary.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';

import 'fixtures.dart';

void main() {
  final dict = Dictionary(testWords);

  group('findWord', () {
    test('ប្រ + មូល = ប្រមូល', () {
      expect(dict.findWord('ប្រ', 'មូល')?.word, 'ប្រមូល');
    });

    test('tap order does not matter', () {
      expect(dict.findWord('មូល', 'ប្រ')?.word, 'ប្រមូល');
      expect(dict.findWord('ាប់', 'ប្រ')?.word, 'ប្រាប់');
    });

    test('two pieces that are not a word give null', () {
      expect(dict.findWord('ប្រ', 'លា'), isNull);
    });

    test('a dependent piece never starts a word', () {
      // If someone adds the fake word "ាប់ប្រ", it still can't match
      // with ាប់ first. Only ប្រ + ាប់ is checked.
      final d = Dictionary([
        const WordEntry(id: 'x', word: 'ាប់ប្រ', part1: 'ាប់', part2: 'ប្រ',
            meaning: '-', roman: '-', tier: 1),
      ]);
      expect(d.findWord('ាប់', 'ប្រ'), isNull);
    });

    test('invisible characters and ◌ do not break matching', () {
      expect(dict.findWord('ប្រ\u200B', '◌ាប់')?.word, 'ប្រាប់');
    });
  });

  group('pairUp', () {
    test('all six Part 3 pieces can be paired', () {
      final pairs = dict.pairUp(['ប្រ', 'មូល', 'សា', 'លា', 'ប្រ', 'ាប់']);
      expect(pairs, isNotNull);
      expect(pairs!.length, 3);
      for (final (a, b) in pairs) {
        expect(dict.findWord(a, b), isNotNull);
      }
    });

    test('Path 1 leftovers: ប្រ + មូល + សា + លា can still pair (ignores position)', () {
      expect(dict.canAllBePaired(['ប្រ', 'មូល', 'សា', 'លា']), isTrue);
    });

    test('pieces that make no word cannot be paired', () {
      expect(dict.pairUp(['ប្រ', 'លា']), isNull);
    });

    test('needed elsewhere: ប្រ + ាប់ is a real word, but it leaves មូល + លា', () {
      expect(dict.findWord('ប្រ', 'ាប់'), isNotNull);
      expect(dict.canAllBePaired(['មូល', 'លា']), isFalse);
    });

    test('empty list is already paired, odd count never is', () {
      expect(dict.pairUp([]), isEmpty);
      expect(dict.pairUp(['សា', 'លា', 'ក']), isNull);
    });
  });

  group('validateWords', () {
    test('the test words are all valid', () {
      expect(validateWords(testWords), isEmpty);
    });

    test('catches a typo in the pieces', () {
      final problems = validateWords([
        const WordEntry(id: 'w1', word: 'ប្រមូល', part1: 'ប្រ', part2: 'មល',
            meaning: 'to collect', roman: 'bra-moul', tier: 2),
      ]);
      expect(problems, hasLength(1));
      expect(problems.first, contains('does not make'));
    });

    test('catches a dependent first piece', () {
      final problems = validateWords([
        const WordEntry(id: 'w1', word: 'ាប់ក', part1: 'ាប់', part2: 'ក',
            meaning: '-', roman: '-', tier: 1),
      ]);
      expect(problems.single, contains('dependent'));
    });

    test('catches duplicate ids and words, and bad tiers', () {
      final problems = validateWords([
        testWords[0],
        testWords[0],
        const WordEntry(id: 'w9', word: 'កាត់', part1: 'ក', part2: 'ាត់',
            meaning: 'to cut', roman: 'kat', tier: 4),
      ]);
      expect(problems, contains('w001: duplicate id'));
      expect(problems, contains('w001: duplicate word "សាលា"'));
      expect(problems, contains('w9: tier must be 1, 2 or 3'));
    });
  });
}
