// Starting a round: a level, the Daily Challenge or Quick Play.
// See GAME_LOGIC.md Part 7 (game_factory.dart) and Part 5.

import '../data/content/layouts.dart';
import 'board.dart';
import 'dictionary.dart';
import 'engine.dart';
import 'generator.dart';
import 'models.dart';
import 'random.dart';

enum PlayMode { level, daily, quick }

/// What the Play screen should start (the /play route argument).
class PlayArgs {
  final PlayMode mode;

  /// Only for [PlayMode.level].
  final int level;

  const PlayArgs.level(this.level) : mode = PlayMode.level;
  const PlayArgs.daily() : mode = PlayMode.daily, level = 0;
  const PlayArgs.quick() : mode = PlayMode.quick, level = 0;
}

/// The Daily Challenge board: same shape, clock and specials every day.
/// Only the words and their places change (seeded by the date).
const dailyLayout = 'stack-20';
const dailyTimeSec = 180;
const dailySpecials = Specials(gold: 2, clock: 1);

/// Quick Play: a short round with no pressure.
const quickLayout = 'stack-12';
const quickTimeSec = 180;

/// Starts a level. [levelWords] are the level's words; if the level has
/// none yet, [allWords] are used (until THEARO's word list is in).
GameEngine startLevel(
  LevelConfig level, {
  required List<WordEntry> allWords,
  required Dictionary dictionary,
  required Rng rng,
}) {
  final byId = {for (final w in allWords) w.id: w};
  final levelWords = [
    for (final id in level.words)
      if (byId[id] != null) byId[id]!,
  ];
  final pool = levelWords.isEmpty ? allWords : levelWords;
  final layout = layoutsById[rng.pick(level.layouts)]!;
  return _start(
    layout,
    pool,
    dictionary,
    rng,
    timeSec: level.timeLimitSec,
    specials: level.specials,
    spread: level.spread,
    hints: level.hints,
    shuffles: level.shuffles,
    fog: level.fog,
    missions: level.missions,
    reviewPool: allWords,
  );
}

/// The Daily Challenge for [date]: the same board for everyone that day.
GameEngine startDaily(
  DateTime date, {
  required List<WordEntry> allWords,
  required Dictionary dictionary,
}) => _start(
  layoutsById[dailyLayout]!,
  allWords,
  dictionary,
  Rng(dailySeed(date)),
  timeSec: dailyTimeSec,
  specials: dailySpecials,
  daily: true,
  reviewPool: allWords,
);

/// Quick Play from the words the player has learned.
GameEngine startQuickPlay({
  required List<WordEntry> learned,
  required List<WordEntry> allWords,
  required Dictionary dictionary,
  required Rng rng,
}) => _start(
  layoutsById[quickLayout]!,
  learned.isEmpty ? allWords : learned,
  dictionary,
  rng,
  timeSec: quickTimeSec,
  reviewPool: allWords,
);

GameEngine _start(
  Layout layout,
  List<WordEntry> pool,
  Dictionary dictionary,
  Rng rng, {
  required int timeSec,
  Specials specials = const Specials(),
  Spread spread = Spread.any,
  int hints = 3,
  int shuffles = 2,
  bool fog = false,
  bool daily = false,
  List<Mission> missions = const [],
  required List<WordEntry> reviewPool,
}) {
  final board = buildBoard(
    layout: layout,
    wordPool: pool,
    rng: rng,
    specials: specials,
    spread: spread,
  );
  if (board == null) {
    throw StateError('Layout ${layout.id} cannot be filled');
  }
  return GameEngine.fromBoard(
    board,
    dictionary: dictionary,
    timeLimitMs: timeSec * 1000,
    rng: rng,
    hints: hints,
    shuffles: shuffles,
    fog: fog,
    daily: daily,
    missions: missions,
    reviewPool: reviewPool,
  );
}
