// Test helper: checks a board can really be cleared, by trying moves.
// It doesn't use the generator, so it's an independent check.

import 'package:khmer_word_mahjong/app/game/board.dart';
import 'package:khmer_word_mahjong/app/game/dictionary.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';

/// True if the tiles that are not removed can all be cleared.
/// Ice is ignored, because the game melts all ice when no move is left.
bool canFinish(List<Tile> board, Dictionary dict) {
  // Work on a copy so the caller's tiles don't change.
  final tiles = [
    for (final t in board)
      Tile(id: t.id, slot: t.slot, face: t.face, removed: t.removed),
  ];
  final n = tiles.length;
  if (n > 62) throw ArgumentError('solver supports up to 62 tiles');

  var start = 0;
  for (var i = 0; i < n; i++) {
    if (tiles[i].removed) start |= 1 << i;
  }
  final full = (1 << n) - 1;
  final failed = <int>{}; // removed-sets we already know are dead ends

  bool solve(int removed) {
    if (removed == full) return true;
    if (failed.contains(removed)) return false;

    for (var i = 0; i < n; i++) {
      tiles[i].removed = (removed >> i) & 1 == 1;
    }
    final open = [for (final t in tiles) if (isOpen(t, tiles)) t];

    for (var i = 0; i < open.length; i++) {
      for (var j = i + 1; j < open.length; j++) {
        if (dict.findWord(open[i].face, open[j].face) == null) continue;
        final next = removed | (1 << open[i].id) | (1 << open[j].id);
        if (solve(next)) return true;
      }
    }
    failed.add(removed);
    return false;
  }

  return solve(start);
}
