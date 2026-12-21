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

/// Gold and clock tiles. Ice is separate (see [Tile.ice]) because it
/// counts down. A tile has at most one special.
enum TileSpecial {
  none,

  /// A match that uses it scores double.
  gold,

  /// A match that uses it adds +10 seconds.
  clock,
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

  TileSpecial special;

  Tile({
    required this.id,
    required this.slot,
    this.face = '',
    this.removed = false,
    this.ice = 0,
    this.special = TileSpecial.none,
  });

  @override
  String toString() => 'Tile($id, $face, $slot'
      '${special != TileSpecial.none ? ', ${special.name}' : ''}'
      '${removed ? ', removed' : ''}${ice > 0 ? ', ice $ice' : ''})';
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

// ---------------------------------------------------------------------------
// Levels and missions. See GAME_LOGIC.md Part 6 and Part 8, "A level".
// ---------------------------------------------------------------------------

enum LevelGroup { beginner, intermediate, advanced }

/// How far apart the two tiles of a pair are placed (easier → harder).
enum Spread { near, any, far }

/// How many special tiles a level has.
class Specials {
  final int gold;
  final int clock;
  final int ice;

  const Specials({this.gold = 0, this.clock = 0, this.ice = 0});

  factory Specials.fromJson(Map<String, dynamic>? json) => Specials(
        gold: (json?['gold'] as int?) ?? 0,
        clock: (json?['clock'] as int?) ?? 0,
        ice: (json?['ice'] as int?) ?? 0,
      );

  int get total => gold + clock + ice;
}

/// One of the two missions shown on a level card. Each one done = +1 star.
///
/// `sealed`: a `switch` over a Mission must handle every kind, so the
/// compiler tells us if we forget one.
sealed class Mission {
  const Mission();

  /// JSON from the API / database, for example {"kind": "combo", "reach": 3}
  factory Mission.fromJson(Map<String, dynamic> json) {
    final kind = json['kind'] as String;
    return switch (kind) {
      'timeLeft' => TimeLeftMission(json['percent'] as int),
      'noHints' => const NoHintsMission(),
      'combo' => ComboMission(json['reach'] as int),
      'maxMistakes' => MaxMistakesMission(json['max'] as int),
      'goldMatches' => GoldMatchesMission(json['count'] as int),
      _ => throw FormatException('Unknown mission kind: $kind'),
    };
  }
}

/// Finish with at least [percent]% of the time left.
class TimeLeftMission extends Mission {
  final int percent;
  const TimeLeftMission(this.percent);
}

/// Finish without using a hint.
class NoHintsMission extends Mission {
  const NoHintsMission();
}

/// Reach a combo of x[reach].
class ComboMission extends Mission {
  final int reach;
  const ComboMission(this.reach);
}

/// Make at most [max] wrong pairs.
class MaxMistakesMission extends Mission {
  final int max;
  const MaxMistakesMission(this.max);
}

/// Make at least [count] matches that use a gold tile.
class GoldMatchesMission extends Mission {
  final int count;
  const GoldMatchesMission(this.count);
}

/// Everything about one level. Levels 1–12 are listed in GAME_LOGIC.md Part 6.
class LevelConfig {
  final int level;
  final String title;
  final LevelGroup group;

  /// Layout ids. One is picked at random each play.
  final List<String> layouts;

  /// Word ids the board can use. If there are more than the layout's
  /// pairs, some are picked at random, so replays use different words.
  final List<String> words;

  final int timeLimitSec;
  final int hints;
  final int shuffles;
  final Specials specials;
  final bool fog;
  final Spread spread;

  /// Always 2.
  final List<Mission> missions;

  /// null = always open (Level 1).
  final int? unlockAfterLevel;

  /// Total stars needed (30 for levels 9–12).
  final int minStars;

  const LevelConfig({
    required this.level,
    required this.title,
    required this.group,
    required this.layouts,
    required this.words,
    required this.timeLimitSec,
    this.hints = 3,
    this.shuffles = 2,
    this.specials = const Specials(),
    this.fog = false,
    this.spread = Spread.any,
    required this.missions,
    this.unlockAfterLevel,
    this.minStars = 0,
  });

  factory LevelConfig.fromJson(Map<String, dynamic> json) => LevelConfig(
        level: json['level'] as int,
        title: json['title'] as String,
        group: LevelGroup.values.byName(json['group'] as String),
        layouts: List<String>.from(json['layouts'] as List),
        words: List<String>.from(json['words'] as List),
        timeLimitSec: json['timeLimitSec'] as int,
        hints: (json['hints'] as int?) ?? 3,
        shuffles: (json['shuffles'] as int?) ?? 2,
        specials: Specials.fromJson(json['specials'] as Map<String, dynamic>?),
        fog: (json['fog'] as bool?) ?? false,
        spread: Spread.values.byName((json['spread'] as String?) ?? 'any'),
        missions: [
          for (final m in json['missions'] as List)
            Mission.fromJson(m as Map<String, dynamic>),
        ],
        unlockAfterLevel: json['unlockAfterLevel'] as int?,
        minStars: (json['minStars'] as int?) ?? 0,
      );
}
