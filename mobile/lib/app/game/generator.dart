// Building a board that can always be finished. See GAME_LOGIC.md Part 9.4.
//
// The trick: we fill the board the same way a player would clear it.
// Each step picks two tiles that are open right now, writes one word's
// pieces on them, and pretends to remove them. That removal order is a
// real way to finish the board, so a solution always exists.

import 'dart:math' show max;

import 'board.dart';
import 'dictionary.dart';
import 'khmer.dart';
import 'models.dart';
import 'random.dart';

/// Matches needed to melt an ice tile.
const iceMatches = 2;

/// How many times we retry before saying a layout can't be filled.
const _attempts = 60;

/// A new board, ready to play.
class GeneratedBoard {
  final String layoutId;
  final List<Tile> tiles;

  /// The words hidden in the board (one per pair, can repeat).
  final List<WordEntry> words;

  const GeneratedBoard({
    required this.layoutId,
    required this.tiles,
    required this.words,
  });
}

/// Builds a board for [layout] from the words in [wordPool].
///
/// Returns null only if the layout itself is broken (it can't be cleared
/// in any order). The layout tests make sure that never happens.
GeneratedBoard? buildBoard({
  required Layout layout,
  required List<WordEntry> wordPool,
  required Rng rng,
  Specials specials = const Specials(),
  Spread spread = Spread.any,
}) {
  final words = pickWords(wordPool, layout.pairs, rng);
  final pairs = [for (final w in words) (clean(w.part1), clean(w.part2))];

  final faces = dealPairs(layout.slots, pairs, rng, spread: spread);
  if (faces == null) return null;

  final tiles = [
    for (var i = 0; i < layout.slots.length; i++)
      Tile(id: i, slot: layout.slots[i], face: faces[i]),
  ];
  assignSpecials(tiles, specials, rng);
  return GeneratedBoard(layoutId: layout.id, tiles: tiles, words: words);
}

/// Picks [count] words from [pool] in random order.
/// If the pool is smaller than [count], words are used more than once.
List<WordEntry> pickWords(List<WordEntry> pool, int count, Rng rng) {
  if (pool.isEmpty) throw ArgumentError('The word pool is empty');
  final shuffled = rng.shuffled(pool);
  return [for (var i = 0; i < count; i++) shuffled[i % shuffled.length]];
}

/// Writes [pairs] onto [slots] so the board can always be cleared.
///
/// Returns the piece for each slot (same order as [slots]), or null if
/// the shape can't be filled (it would need two open tiles and has fewer).
List<String>? dealPairs(
  List<Slot> slots,
  List<PiecePair> pairs,
  Rng rng, {
  Spread spread = Spread.any,
}) {
  if (slots.length != pairs.length * 2) {
    throw ArgumentError(
        '${slots.length} slots need ${slots.length ~/ 2} pairs, got ${pairs.length}');
  }

  for (var attempt = 0; attempt < _attempts; attempt++) {
    final virtual = [
      for (var i = 0; i < slots.length; i++) Tile(id: i, slot: slots[i]),
    ];
    final faces = List<String>.filled(slots.length, '');
    var stuck = false;

    for (final (p1, p2) in rng.shuffled(pairs)) {
      final open = [for (final t in virtual) if (isOpen(t, virtual)) t];
      if (open.length < 2) {
        stuck = true;
        break;
      }
      final (t1, t2) = _pickTwo(open, rng, spread);
      faces[t1.id] = p1;
      faces[t2.id] = p2;
      t1.removed = true; // pretend the player took them
      t2.removed = true;
    }
    if (!stuck) return faces;
  }
  return null;
}

/// Picks two different open tiles.
/// near = the second one close to the first (easier),
/// far = the second one far away (harder), any = random.
(Tile, Tile) _pickTwo(List<Tile> open, Rng rng, Spread spread) {
  final first = rng.pick(open);
  final others = [for (final t in open) if (!identical(t, first)) t];
  if (spread == Spread.any || others.length == 1) {
    return (first, rng.pick(others));
  }

  int distance(Tile t) =>
      (t.slot.x - first.slot.x).abs() +
      (t.slot.y - first.slot.y).abs() +
      (t.slot.z - first.slot.z).abs();

  others.sort((a, b) => spread == Spread.near
      ? distance(a).compareTo(distance(b))
      : distance(b).compareTo(distance(a)));
  // Pick from the closest (or farthest) third, so it's still a bit random.
  final best = others.sublist(0, max(1, (others.length / 3).ceil()));
  return (first, rng.pick(best));
}

/// Marks random tiles as gold, clock or ice. At most one special per tile.
void assignSpecials(List<Tile> tiles, Specials specials, Rng rng) {
  if (specials.total > tiles.length) {
    throw ArgumentError(
        '${specials.total} special tiles do not fit on ${tiles.length} tiles');
  }
  final order = rng.shuffled(tiles);
  var i = 0;
  for (var k = 0; k < specials.gold; k++) {
    order[i++].special = TileSpecial.gold;
  }
  for (var k = 0; k < specials.clock; k++) {
    order[i++].special = TileSpecial.clock;
  }
  for (var k = 0; k < specials.ice; k++) {
    order[i++].ice = iceMatches;
  }
}

/// The Shuffle button: re-deals the writing on the tiles that are left, so
/// the board can still be finished. Tiles stay in place, and gold, clock
/// and ice stay with their tile.
///
/// Returns false (and changes nothing) if the leftover pieces can't all
/// be paired into words, which shouldn't happen in a normal game.
bool reshuffle(List<Tile> tiles, Dictionary dict, Rng rng) {
  final remaining = [for (final t in tiles) if (!t.removed) t];
  if (remaining.isEmpty) return false;

  final pairs = dict.pairUp([for (final t in remaining) t.face]);
  if (pairs == null) return false;

  final faces = dealPairs([for (final t in remaining) t.slot], pairs, rng);
  if (faces == null) return false;

  for (var i = 0; i < remaining.length; i++) {
    remaining[i].face = faces[i];
  }
  return true;
}
