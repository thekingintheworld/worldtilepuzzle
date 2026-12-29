import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/data/content/layouts.dart';
import 'package:khmer_word_mahjong/app/game/board.dart';
import 'package:khmer_word_mahjong/app/game/dictionary.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';

import 'fixtures.dart';

// Tile ids on the Part 3 board
const a = 0, b = 1, c = 2, d = 3, e = 4, f = 5;

void main() {
  final dict = Dictionary(testWords);

  /// Removes two tiles the way a match would, after checking they are
  /// both pickable and make a word.
  void match(List<Tile> tiles, int id1, int id2) {
    final t1 = tiles[id1], t2 = tiles[id2];
    expect(isPickable(t1, tiles), isTrue, reason: '$t1 should be pickable');
    expect(isPickable(t2, tiles), isTrue, reason: '$t2 should be pickable');
    expect(
      dict.findWord(t1.face, t2.face),
      isNotNull,
      reason: '${t1.face} + ${t2.face} should be a word',
    );
    t1.removed = true;
    t2.removed = true;
  }

  /// Any pair of pickable tiles that makes a word?
  bool anyMove(List<Tile> tiles) {
    final open = pickableTiles(tiles);
    for (var i = 0; i < open.length; i++) {
      for (var j = i + 1; j < open.length; j++) {
        if (dict.findWord(open[i].face, open[j].face) != null) return true;
      }
    }
    return false;
  }

  group('Part 3 example board', () {
    test('at the start only A, E and F are open', () {
      final tiles = part3Board();
      expect(pickableIds(tiles), [a, e, f]);
    });

    test('B and C are locked because F is on top', () {
      final tiles = part3Board();
      expect(isOpen(tiles[b], tiles), isFalse);
      expect(isOpen(tiles[c], tiles), isFalse);
    });

    test('D is locked because both sides are taken', () {
      final tiles = part3Board();
      expect(isOpen(tiles[d], tiles), isFalse);
    });

    test('Path 1: E + F, then only A and D are open, and no moves left', () {
      final tiles = part3Board();
      match(tiles, e, f);
      expect(pickableIds(tiles), [a, d]);
      expect(anyMove(tiles), isFalse);
    });

    test('Path 2: A + F, then B + E, then C + D clears the board', () {
      final tiles = part3Board();
      match(tiles, a, f); // ប្រាប់
      expect(pickableIds(tiles), [b, e]);
      match(tiles, b, e); // ប្រមូល
      expect(pickableIds(tiles), [c, d]);
      match(tiles, c, d); // សាលា
      expect(tiles.every((t) => t.removed), isTrue);
    });
  });

  group('isOpen and isPickable', () {
    test('a removed tile is never open', () {
      final tiles = part3Board();
      tiles[a].removed = true;
      expect(isOpen(tiles[a], tiles), isFalse);
    });

    test('an iced tile is open but not pickable', () {
      final tiles = part3Board();
      tiles[a].ice = 2;
      expect(isOpen(tiles[a], tiles), isTrue);
      expect(isPickable(tiles[a], tiles), isFalse);
    });

    test('a tile in another row does not block the side', () {
      final tiles = [
        Tile(id: 0, slot: const Slot(2, 0, 0)),
        Tile(id: 1, slot: const Slot(0, 2, 0)), // below-left, other row
        Tile(id: 2, slot: const Slot(4, 2, 0)), // below-right, other row
      ];
      // Rows are 2 apart, so tile 0 has both sides free.
      expect(isOpen(tiles[0], tiles), isTrue);
    });

    test('a tile half a row away still blocks the side', () {
      final tiles = [
        Tile(id: 0, slot: const Slot(2, 0, 0)),
        Tile(id: 1, slot: const Slot(0, 1, 0)),
        Tile(id: 2, slot: const Slot(4, 1, 0)),
      ];
      expect(isOpen(tiles[0], tiles), isFalse);
    });
  });

  group('buildSlots', () {
    test('stack-12: 4×2 base + 2×2 on top = 12 slots, 6 pairs', () {
      final layout = Layout(
        'stack-12',
        buildSlots(const [
          Block(cols: 4, rows: 2, z: 0),
          Block(cols: 2, rows: 2, z: 1, offsetX: 2),
        ]),
      );
      expect(layout.slots, hasLength(12));
      expect(layout.pairs, 6);
      expect(
        layout.slots.where((s) => s.z == 1),
        containsAll(const [
          Slot(2, 0, 1),
          Slot(4, 0, 1),
          Slot(2, 2, 1),
          Slot(4, 2, 1),
        ]),
      );
    });

    test('no two slots in the same place', () {
      final slots = buildSlots(const [
        Block(cols: 5, rows: 3, z: 0),
        Block(cols: 4, rows: 2, z: 1, offsetX: 1, offsetY: 1),
      ]);
      expect(slots.toSet(), hasLength(slots.length));
    });
  });

  group('canClearShape', () {
    test('2 tiles side by side can be cleared', () {
      expect(canClearShape(const [Slot(0, 0, 0), Slot(4, 0, 0)]), isTrue);
    });

    test('2 tiles stacked on each other can never be cleared', () {
      expect(canClearShape(const [Slot(0, 0, 0), Slot(0, 0, 1)]), isFalse);
    });

    test('a stack of 2 is fine while other tiles are left to pair with', () {
      expect(
        canClearShape(const [
          Slot(0, 0, 0),
          Slot(0, 0, 1),
          Slot(4, 0, 0),
          Slot(8, 0, 0),
        ]),
        isTrue,
      );
    });

    test('an odd number of tiles can never be cleared', () {
      expect(canClearShape(const [Slot(0, 0, 0)]), isFalse);
    });

    test('every layout can be cleared', () {
      for (final layout in allLayouts) {
        expect(canClearShape(layout.slots), isTrue, reason: layout.id);
      }
    });
  });
}
