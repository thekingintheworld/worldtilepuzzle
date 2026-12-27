// Board shape and the "open tile" rule. See GAME_LOGIC.md Part 2 and 9.1.

import 'models.dart';

/// Do two slots overlap (one would rest on the other if stacked)?
/// Tiles are 2 × 2 in half-tile units.
bool overlaps(Slot a, Slot b) =>
    (a.x - b.x).abs() < 2 && (a.y - b.y).abs() < 2;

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
List<Tile> pickableTiles(List<Tile> tiles) =>
    [for (final t in tiles) if (isPickable(t, tiles)) t];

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
