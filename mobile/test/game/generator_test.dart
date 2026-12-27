import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/data/content/layouts.dart';
import 'package:khmer_word_mahjong/app/game/board.dart';
import 'package:khmer_word_mahjong/app/game/dictionary.dart';
import 'package:khmer_word_mahjong/app/game/generator.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';
import 'package:khmer_word_mahjong/app/game/random.dart';

import 'fixtures.dart';
import 'solver.dart';

void main() {
  final dict = Dictionary(testWords);

  GeneratedBoard build(String layoutId, int seed,
          {Specials specials = const Specials(), Spread spread = Spread.any}) =>
      buildBoard(
        layout: layoutsById[layoutId]!,
        wordPool: testWords,
        rng: Rng(seed),
        specials: specials,
        spread: spread,
      )!;

  group('buildBoard', () {
    test('same seed builds the same board', () {
      final a = build('wide-20', 20261219, specials: const Specials(gold: 2, ice: 2));
      final b = build('wide-20', 20261219, specials: const Specials(gold: 2, ice: 2));
      expect(a.tiles.map((t) => '${t.face}/${t.special}/${t.ice}'),
          b.tiles.map((t) => '${t.face}/${t.special}/${t.ice}'));
    });

    test('different seeds build different boards', () {
      final faces = {
        for (var seed = 0; seed < 20; seed++)
          build('wide-20', seed).tiles.map((t) => t.face).join(),
      };
      expect(faces.length, greaterThan(15));
    });

    test('the board holds exactly the pieces of its words', () {
      final board = build('stack-12', 5);
      final fromWords = [
        for (final w in board.words) ...[w.part1, w.part2],
      ]..sort();
      expect(board.tiles.map((t) => t.face).toList()..sort(), fromWords);
    });

    // The most important test (GAME_LOGIC.md Part 12 checklist):
    // every board the generator makes can really be cleared.
    for (final layout in allLayouts) {
      test('500 random ${layout.id} boards can all be finished', () {
        for (var seed = 1; seed <= 500; seed++) {
          final board = buildBoard(
              layout: layout, wordPool: testWords, rng: Rng(seed));
          expect(board, isNotNull, reason: 'seed $seed could not fill');
          expect(canFinish(board!.tiles, dict), isTrue,
              reason: '${layout.id} seed $seed cannot be finished');
        }
      });
    }
  });

  group('specials', () {
    test('puts the right number of gold, clock and ice tiles', () {
      final board = build('pyramid-24', 9,
          specials: const Specials(gold: 2, clock: 2, ice: 3));
      final tiles = board.tiles;
      expect(tiles.where((t) => t.special == TileSpecial.gold), hasLength(2));
      expect(tiles.where((t) => t.special == TileSpecial.clock), hasLength(2));
      expect(tiles.where((t) => t.ice == iceMatches), hasLength(3));
    });

    test('never puts two specials on one tile', () {
      for (var seed = 0; seed < 50; seed++) {
        final board = build('wide-20', seed,
            specials: const Specials(gold: 3, clock: 3, ice: 3));
        for (final t in board.tiles) {
          expect(t.ice > 0 && t.special != TileSpecial.none, isFalse);
        }
      }
    });

    test('too many specials for the board is an error', () {
      expect(
          () => assignSpecials([Tile(id: 0, slot: const Slot(0, 0, 0))],
              const Specials(gold: 1, ice: 1), Rng(1)),
          throwsArgumentError);
    });
  });

  group('spread', () {
    // Unique made-up pieces, so we can find where each pair landed.
    final pairs = [for (var i = 0; i < 10; i++) ('a$i', 'b$i')];

    double averageDistance(Spread spread) {
      final slots = layoutsById['wide-20']!.slots;
      var total = 0, count = 0;
      for (var seed = 0; seed < 200; seed++) {
        final faces = dealPairs(slots, pairs, Rng(seed), spread: spread)!;
        for (var i = 0; i < 10; i++) {
          final s1 = slots[faces.indexOf('a$i')];
          final s2 = slots[faces.indexOf('b$i')];
          total += (s1.x - s2.x).abs() + (s1.y - s2.y).abs();
          count++;
        }
      }
      return total / count;
    }

    test('far puts pairs further apart than near', () {
      final near = averageDistance(Spread.near);
      final any = averageDistance(Spread.any);
      final far = averageDistance(Spread.far);
      expect(near, lessThan(any));
      expect(any, lessThan(far));
    });
  });

  group('dealPairs', () {
    test('wrong number of pairs for the slots is an error', () {
      expect(() => dealPairs(layoutsById['grid-8']!.slots, [('a', 'b')], Rng(1)),
          throwsArgumentError);
    });
  });

  group('reshuffle', () {
    test('Part 3 Path 1 dead end: shuffle makes it finishable again', () {
      final tiles = part3Board();
      tiles[4].removed = true; // E
      tiles[5].removed = true; // F
      expect(canFinish(tiles, dict), isFalse); // stuck: ប្រ and លា open

      final before = [for (final t in tiles) if (!t.removed) t.face]..sort();
      expect(reshuffle(tiles, dict, Rng(1)), isTrue);
      final after = [for (final t in tiles) if (!t.removed) t.face]..sort();

      expect(after, before); // same pieces, just moved
      expect(canFinish(tiles, dict), isTrue);
    });

    test('works on many half-played boards', () {
      for (var seed = 0; seed < 100; seed++) {
        final board = build('pyramid-24', seed);
        // Remove some open pairs, as if the player played a bit.
        final rng = Rng(seed + 1000);
        for (var k = 0; k < 4; k++) {
          final open = pickableTiles(board.tiles);
          for (var i = 0; i < open.length; i++) {
            final partners = [
              for (var k = i + 1; k < open.length; k++)
                if (dict.findWord(open[i].face, open[k].face) != null) k,
            ];
            if (partners.isNotEmpty) {
              open[i].removed = true;
              open[rng.pick(partners)].removed = true;
              break;
            }
          }
        }
        if (!dict.canAllBePaired(
            [for (final t in board.tiles) if (!t.removed) t.face])) {
          continue;
        }
        expect(reshuffle(board.tiles, dict, Rng(seed)), isTrue);
        expect(canFinish(board.tiles, dict), isTrue, reason: 'seed $seed');
      }
    });

    test('returns false and changes nothing if the pieces cannot pair', () {
      final tiles = [
        Tile(id: 0, slot: const Slot(0, 0, 0), face: 'ប្រ'),
        Tile(id: 1, slot: const Slot(2, 0, 0), face: 'លា'),
      ];
      expect(reshuffle(tiles, dict, Rng(1)), isFalse);
      expect(tiles.map((t) => t.face), ['ប្រ', 'លា']);
    });
  });
}
