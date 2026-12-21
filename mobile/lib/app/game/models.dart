// Basic game data. Plain Dart: no Flutter or GetX imports in lib/app/game/.
// See GAME_LOGIC.md Part 8.

/// A position on the board, in half-tile units.
///
/// Every tile is 2 wide and 2 tall, so a tile can sit halfway across
/// two tiles below it (x = 3 sits on x = 2 and x = 4).
class Slot {
  final int x;
  final int y;

  /// Layer. 0 = bottom.
  final int z;

  const Slot(this.x, this.y, this.z);

  @override
  bool operator ==(Object other) =>
      other is Slot && other.x == x && other.y == y && other.z == z;

  @override
  int get hashCode => Object.hash(x, y, z);

  @override
  String toString() => 'Slot($x, $y, $z)';
}

/// One tile on the board during a round.
///
/// [removed], [ice] and [face] change while playing (match, ice cracks,
/// shuffle), so they are not final.
class Tile {
  /// Index of the tile on the board, also its slot index in the layout.
  final int id;
  final Slot slot;

  /// The Khmer piece written on the tile, already cleaned (see khmer.dart).
  /// Empty while the generator is still filling the board.
  String face;

  bool removed;

  /// Matches still needed before this tile can be picked. 0 = not frozen.
  int ice;

  Tile({
    required this.id,
    required this.slot,
    this.face = '',
    this.removed = false,
    this.ice = 0,
  });

  @override
  String toString() =>
      'Tile($id, $face, $slot${removed ? ', removed' : ''}${ice > 0 ? ', ice $ice' : ''})';
}

/// A word in the dictionary: two pieces that join into it.
class WordEntry {
  /// 'w004'
  final String id;

  /// 'សាលា'
  final String word;

  /// 'សា'. part1 + part2 must equal word exactly.
  final String part1;

  /// 'លា'
  final String part2;

  /// English meaning, 'school'
  final String meaning;

  /// How to say it, 'saa-laa'
  final String roman;

  /// 1, 2 or 3
  final int tier;

  const WordEntry({
    required this.id,
    required this.word,
    required this.part1,
    required this.part2,
    required this.meaning,
    required this.roman,
    required this.tier,
  });

  factory WordEntry.fromJson(Map<String, dynamic> json) => WordEntry(
        id: json['id'] as String,
        word: json['word'] as String,
        part1: json['part1'] as String,
        part2: json['part2'] as String,
        meaning: json['meaning'] as String,
        roman: json['roman'] as String,
        tier: json['tier'] as int,
      );

  @override
  String toString() => 'WordEntry($id, $word = $part1 + $part2)';
}
