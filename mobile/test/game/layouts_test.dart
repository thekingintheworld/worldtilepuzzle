import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/data/content/layouts.dart';
import 'package:khmer_word_mahjong/app/game/board.dart';

void main() {
  // id: (pairs, layers), from the table in layouts.dart
  const expected = {
    'grid-8': (4, 1),
    'split-8': (4, 1),
    'grid-10': (5, 1),
    'pyramid-10': (5, 1),
    'stack-12': (6, 2),
    'bridge-12': (6, 2),
    'stack-20': (10, 2),
    'wide-20': (10, 2),
    'pyramid-24': (12, 3),
    'wide-24': (12, 3),
    'tower-28': (14, 3),
    'wide-28': (14, 3),
    'wide-32': (16, 3),
    'summit-32': (16, 4),
  };

  test('every layout is listed once', () {
    expect(allLayouts.map((l) => l.id).toList(), expected.keys.toList());
    expect(layoutsById, hasLength(allLayouts.length));
  });

  for (final layout in allLayouts) {
    group(layout.id, () {
      final (pairs, layers) = expected[layout.id]!;

      test('has $pairs pairs and $layers layer(s)', () {
        expect(layout.slots.length, pairs * 2);
        expect(layout.pairs, pairs);
        expect(layout.slots.map((s) => s.z).toSet(), hasLength(layers));
      });

      test('no two tiles in the same place on a layer', () {
        final s = layout.slots;
        for (var i = 0; i < s.length; i++) {
          for (var j = i + 1; j < s.length; j++) {
            if (s[i].z != s[j].z) continue;
            expect(overlaps(s[i], s[j]), isFalse,
                reason: '${s[i]} and ${s[j]} overlap');
          }
        }
      });

      test('no floating tiles: every upper tile rests on one below', () {
        for (final s in layout.slots.where((s) => s.z > 0)) {
          final supported = layout.slots
              .any((below) => below.z == s.z - 1 && overlaps(below, s));
          expect(supported, isTrue, reason: '$s floats in the air');
        }
      });
    });
  }
}
