import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/game/random.dart';

void main() {
  group('Rng (mulberry32)', () {
    // Reference numbers from the JavaScript mulberry32, so we know our
    // Dart version is exactly the same algorithm.
    test('seed 0 gives the same numbers as JavaScript', () {
      final rng = Rng(0);
      expect([for (var i = 0; i < 4; i++) rng.nextUint32()],
          [1144304738, 1416247, 958946056, 627933444]);
    });

    test('seed 20261219 gives the same numbers as JavaScript', () {
      final rng = Rng(20261219);
      expect([for (var i = 0; i < 4; i++) rng.nextUint32()],
          [3076533518, 672413146, 1780312709, 3539513757]);
    });

    test('same seed, same sequence', () {
      final a = Rng(42), b = Rng(42);
      for (var i = 0; i < 100; i++) {
        expect(a.nextInt(1000), b.nextInt(1000));
      }
    });

    test('nextInt stays in range and hits every value', () {
      final rng = Rng(7);
      final seen = <int>{};
      for (var i = 0; i < 1000; i++) {
        final n = rng.nextInt(6);
        expect(n, inInclusiveRange(0, 5));
        seen.add(n);
      }
      expect(seen, hasLength(6));
    });

    test('nextInt(0) is an error', () {
      expect(() => Rng(1).nextInt(0), throwsArgumentError);
    });

    test('shuffled keeps every item and does not change the original', () {
      final original = [1, 2, 3, 4, 5, 6, 7, 8];
      final result = Rng(3).shuffled(original);
      expect(original, [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(result..sort(), original);
    });
  });

  group('dailySeed', () {
    test('is the date as a number', () {
      expect(dailySeed(DateTime(2026, 12, 19)), 20261219);
      expect(dailySeed(DateTime(2027, 1, 8)), 20270108);
    });

    test('ignores the time of day', () {
      expect(dailySeed(DateTime(2026, 12, 19, 23, 59)),
          dailySeed(DateTime(2026, 12, 19, 0, 1)));
    });
  });
}
