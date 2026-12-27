import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/game/khmer.dart';

void main() {
  group('clean', () {
    test('removes zero-width space that Khmer keyboards add', () {
      expect(clean('សា\u200Bលា'), 'សាលា');
    });

    test('removes the dotted circle and spaces around', () {
      expect(clean(' ◌ាប់ '), 'ាប់');
    });

    test('leaves normal text alone', () {
      expect(clean('ប្រមូល'), 'ប្រមូល');
    });
  });

  group('startsWithDependent', () {
    test('vowel ending is dependent', () {
      expect(startsWithDependent('ាប់'), isTrue);
    });

    test('subscript consonant (starts with COENG) is dependent', () {
      expect(startsWithDependent('្រ'), isTrue);
    });

    test('a normal consonant is not dependent', () {
      expect(startsWithDependent('ប្រ'), isFalse);
      expect(startsWithDependent('សា'), isFalse);
    });

    test('empty text is not dependent', () {
      expect(startsWithDependent(''), isFalse);
    });
  });

  group('display', () {
    test('adds ◌ in front of dependent pieces only', () {
      expect(display('ាប់'), '◌ាប់');
      expect(display('ប្រ'), 'ប្រ');
    });
  });
}
