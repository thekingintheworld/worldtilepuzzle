// Small word list for tests only. The real content goes in
// lib/app/data/content/words.dart (THEARO's task).

import 'package:khmer_word_mahjong/app/game/board.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';

const testWords = [
  // The 3 words from the GAME_LOGIC.md Part 3 example
  WordEntry(id: 'w001', word: 'សាលា', part1: 'សា', part2: 'លា',
      meaning: 'school', roman: 'saa-laa', tier: 1),
  WordEntry(id: 'w002', word: 'ប្រមូល', part1: 'ប្រ', part2: 'មូល',
      meaning: 'to collect', roman: 'bra-moul', tier: 2),
  WordEntry(id: 'w003', word: 'ប្រាប់', part1: 'ប្រ', part2: 'ាប់',
      meaning: 'to tell', roman: 'prap', tier: 2),
  // Extra words
  WordEntry(id: 'w004', word: 'កាត់', part1: 'ក', part2: 'ាត់',
      meaning: 'to cut', roman: 'kat', tier: 1),
  WordEntry(id: 'w005', word: 'ភាសា', part1: 'ភា', part2: 'សា',
      meaning: 'language', roman: 'phea-saa', tier: 1),
];

/// The six-tile board from GAME_LOGIC.md Part 3.
///
/// ```
/// Top layer:              [F]
/// Bottom layer:   [A] [B] [C] [D] [E]
/// ```
/// F sits on top of B and C, half on each.
/// Ids: A=0, B=1, C=2, D=3, E=4, F=5
List<Tile> part3Board() => [
      Tile(id: 0, slot: const Slot(0, 0, 0), face: 'ប្រ'), // A
      Tile(id: 1, slot: const Slot(2, 0, 0), face: 'មូល'), // B
      Tile(id: 2, slot: const Slot(4, 0, 0), face: 'សា'), // C
      Tile(id: 3, slot: const Slot(6, 0, 0), face: 'លា'), // D
      Tile(id: 4, slot: const Slot(8, 0, 0), face: 'ប្រ'), // E
      Tile(id: 5, slot: const Slot(3, 0, 1), face: 'ាប់'), // F
    ];

/// Ids of the tiles that can be picked right now, sorted.
List<int> pickableIds(List<Tile> tiles) =>
    pickableTiles(tiles).map((t) => t.id).toList()..sort();
