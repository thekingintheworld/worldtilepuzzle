// Board shape and the "open tile" rule. See GAME_LOGIC.md Part 2 and 9.1.

import 'models.dart';

/// Do two slots overlap (one would rest on the other if stacked)?
/// Tiles are 2 × 2 in half-tile units.
bool overlaps(Slot a, Slot b) => (a.x - b.x).abs() < 2 && (a.y - b.y).abs() < 2;

/// A tile is open when nothing is on top of it AND at least one side
/// (left or right) is free.
bool isOpen(Tile tile, List<Tile> tiles) {
  if (tile.removed) return false;
  final b = tile.slot;
  var leftTaken = false;
  var rightTaken = false;

  for (final t in tiles) {
    if (identical(t, tile) || t.removed) continue;
    final a = t.slot;
    if (a.z > b.z && overlaps(a, b)) return false; // something on top
    if (a.z == b.z && (a.y - b.y).abs() < 2) {
      // same layer, same row
      if (a.x == b.x - 2) leftTaken = true;
      if (a.x == b.x + 2) rightTaken = true;
    }
  }
  return !leftTaken || !rightTaken;
}

/// A tile can be picked when it's open and not frozen.
bool isPickable(Tile tile, List<Tile> tiles) =>
    tile.ice == 0 && isOpen(tile, tiles);

/// All tiles the player can pick right now.
List<Tile> pickableTiles(List<Tile> tiles) => [
  for (final t in tiles)
    if (isPickable(t, tiles)) t,
];

/// Can tiles on these [slots] all be removed, two open tiles at a time, in
/// some order? Only the shape counts, not the pieces.
///
/// If not, the board is dead and no shuffle can fix it. Example: the last
/// 2 tiles stacked on top of each other (the bottom one never opens).
/// Very big searches stop early and answer true (the old behaviour).
bool canClearShape(List<Slot> slots) {
  final n = slots.length;
  if (n.isOdd) return false;
  if (n == 0) return true;

  // For each slot: the slots on top of it, and its left / right neighbours.
  final above = List.generate(n, (_) => <int>[]);
  final left = List.generate(n, (_) => <int>[]);
  final right = List.generate(n, (_) => <int>[]);
  for (var i = 0; i < n; i++) {
    final b = slots[i];
    for (var j = 0; j < n; j++) {
      if (i == j) continue;
      final a = slots[j];
      if (a.z > b.z && overlaps(a, b)) above[i].add(j);
      if (a.z == b.z && (a.y - b.y).abs() < 2) {
        if (a.x == b.x - 2) left[i].add(j);
        if (a.x == b.x + 2) right[i].add(j);
      }
    }
  }

  final removed = List<bool>.filled(n, false);
  bool gone(int j) => removed[j];
  bool open(int i) =>
      !removed[i] &&
      above[i].every(gone) &&
      (left[i].every(gone) || right[i].every(gone));

  // Higher tiles first: taking them early frees the ones below.
  final order = List.generate(n, (i) => i)
    ..sort((a, b) => slots[b].z.compareTo(slots[a].z));
  final failed = <String>{};
  var budget = 5000;

  bool solve(int count) {
    if (count == 0) return true;
    final key = String.fromCharCodes([for (final r in removed) r ? 49 : 48]);
    if (failed.contains(key)) return false;
    if (--budget < 0) return true;
    final opens = [
      for (final i in order)
        if (open(i)) i,
    ];
    for (var a = 0; a < opens.length; a++) {
      for (var b = a + 1; b < opens.length; b++) {
        removed[opens[a]] = removed[opens[b]] = true;
        final ok = solve(count - 2);
        removed[opens[a]] = removed[opens[b]] = false;
        if (ok) return true;
      }
    }
    failed.add(key);
    return false;
  }

  return solve(n);
}

/// A rectangle of tiles on one layer, used to build board shapes.
class Block {
  final int cols;
  final int rows;
  final int z;

  /// Shift in half-tile units. offsetX: 1 puts the block half a tile right.
  final int offsetX;
  final int offsetY;

  const Block({
    required this.cols,
    required this.rows,
    required this.z,
    this.offsetX = 0,
    this.offsetY = 0,
  });
}

/// Builds slots from blocks, so we don't write every slot by hand.
///
/// 'stack-12': a 4×2 base with a 2×2 block on top → 12 slots, 6 pairs
/// ```dart
/// buildSlots([
///   Block(cols: 4, rows: 2, z: 0),
///   Block(cols: 2, rows: 2, z: 1, offsetX: 2),
/// ]);
/// ```
List<Slot> buildSlots(List<Block> blocks) => [
  for (final b in blocks)
    for (var r = 0; r < b.rows; r++)
      for (var c = 0; c < b.cols; c++)
        Slot(b.offsetX + c * 2, b.offsetY + r * 2, b.z),
];

/// A named board shape. Slot count = pairs × 2.
class Layout {
  final String id;
  final List<Slot> slots;

  const Layout(this.id, this.slots);

  int get pairs => slots.length ~/ 2;
}
