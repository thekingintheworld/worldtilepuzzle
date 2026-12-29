// One round of the game. See GAME_LOGIC.md Part 9.5.
//
// Plain Dart, no Flutter: PlayController (GetX) calls these methods and
// shows engine.snapshot() on the screen.

import 'board.dart';
import 'dictionary.dart';
import 'generator.dart';
import 'models.dart';
import 'random.dart';
import 'scoring.dart';

enum GameStatus { playing, paused, won, noMoves, timeUp }

enum TapResult {
  /// The game is not running, or the tile is gone or locked.
  blocked,

  /// The tile is open but still under ice.
  frozen,

  /// First tile picked.
  selected,

  /// The same tile tapped again.
  deselected,

  /// The two pieces don't make a word (−3 s, combo reset).
  invalid,

  /// A real word, but using it would leave tiles that can't be paired, or
  /// a shape that can't be cleared (see canClearShape).
  neededElsewhere,

  /// A word! Both tiles are removed.
  matched,
}

/// Two tiles that make a word right now.
class Move {
  final int a;
  final int b;
  final WordEntry word;

  const Move(this.a, this.b, this.word);

  @override
  String toString() => 'Move($a, $b, ${word.word})';
}

/// What the last match gave (for the green card, M7).
class MatchInfo {
  final WordEntry word;
  final int points;
  final int combo;
  final bool gold;
  final bool clock;

  const MatchInfo({
    required this.word,
    required this.points,
    required this.combo,
    required this.gold,
    required this.clock,
  });
}

/// The quick question on Level Complete: "What does សៀវភៅ mean?"
class ReviewQuestion {
  final WordEntry word;

  /// 4 meanings (or fewer if the dictionary is tiny), one of them right.
  final List<String> options;
  final int correctIndex;

  const ReviewQuestion(this.word, this.options, this.correctIndex);
}

/// One tile as the screen sees it.
class TileView {
  final int id;
  final Slot slot;
  final String face;
  final bool removed;
  final int ice;
  final TileSpecial special;

  /// Nothing on top and a free side.
  final bool open;
  final bool selected;
  final bool hinted;

  /// Fog: a locked tile shows "?" instead of its piece.
  final bool hidden;

  const TileView({
    required this.id,
    required this.slot,
    required this.face,
    required this.removed,
    required this.ice,
    required this.special,
    required this.open,
    required this.selected,
    required this.hinted,
    required this.hidden,
  });
}

/// Plain data for the screen, made after every action.
class GameSnapshot {
  final List<TileView> tiles;
  final GameStatus status;
  final int score;
  final int combo;
  final int timeLeftMs;
  final int timeLimitMs;
  final int pairsDone;
  final int pairsTotal;
  final int hintsLeft;
  final int shufflesLeft;

  /// The piece on the selected tile, or null.
  final String? selectedFace;

  const GameSnapshot({
    required this.tiles,
    required this.status,
    required this.score,
    required this.combo,
    required this.timeLeftMs,
    required this.timeLimitMs,
    required this.pairsDone,
    required this.pairsTotal,
    required this.hintsLeft,
    required this.shufflesLeft,
    required this.selectedFace,
  });

  bool get isOver =>
      status == GameStatus.won ||
      status == GameStatus.noMoves ||
      status == GameStatus.timeUp;
}

class GameEngine {
  GameEngine({
    required this.tiles,
    required this.dictionary,
    required this.timeLimitMs,
    required Rng rng,
    this.hintsLeft = 3,
    this.shufflesLeft = 2,
    this.fog = false,
    this.daily = false,
    this.missions = const [],
    List<WordEntry>? reviewPool,
  }) : _rng = rng,
       _reviewPool = reviewPool ?? const [],
       timeLeftMs = timeLimitMs,
       pairsTotal = tiles.length ~/ 2 {
    _checkBoard();
  }

  /// A new round on a board from [buildBoard].
  factory GameEngine.fromBoard(
    GeneratedBoard board, {
    required Dictionary dictionary,
    required int timeLimitMs,
    required Rng rng,
    int hints = 3,
    int shuffles = 2,
    bool fog = false,
    bool daily = false,
    List<Mission> missions = const [],
    List<WordEntry>? reviewPool,
  }) => GameEngine(
    tiles: board.tiles,
    dictionary: dictionary,
    timeLimitMs: timeLimitMs,
    rng: rng,
    hintsLeft: hints,
    shufflesLeft: shuffles,
    fog: fog,
    daily: daily,
    missions: missions,
    reviewPool: reviewPool ?? board.words,
  );

  final List<Tile> tiles;
  final Dictionary dictionary;
  final int timeLimitMs;
  final bool fog;

  /// Daily Challenge: +50 when the board is cleared.
  final bool daily;
  final List<Mission> missions;
  final int pairsTotal;
  final Rng _rng;

  /// Words the wrong answers of the review question come from.
  final List<WordEntry> _reviewPool;

  GameStatus status = GameStatus.playing;
  int score = 0;
  int combo = 0;
  int bestCombo = 0;
  int mistakes = 0;
  int hintsUsed = 0;
  int hintsLeft;
  int shufflesLeft;
  int goldMatches = 0;
  int timeLeftMs;

  /// Play time so far (paused time not counted), for "Time used".
  int playedMs = 0;

  /// Points added when the board was cleared.
  int timeBonusPoints = 0;
  int dailyBonusPoints = 0;
  int reviewPoints = 0;

  /// Words matched this round, in order (can repeat).
  final List<WordEntry> found = [];

  /// The selected tile, or null.
  int? selectedId;

  /// The two tiles the last hint lit up.
  Move? hinted;

  /// Set after a match (green card).
  MatchInfo? lastMatch;

  /// The two pieces of the last pair that did not work (red / gold card).
  (String, String)? lastTried;

  /// Set when the board is cleared.
  ReviewQuestion? review;

  /// null = not answered yet.
  bool? reviewCorrect;

  DateTime? _lastMatchAt;

  int get pairsDone => found.length;

  Tile _tile(int id) => tiles.firstWhere((t) => t.id == id);

  List<Tile> get _left => [
    for (final t in tiles)
      if (!t.removed) t,
  ];

  // ---------- Actions ----------

  TapResult tap(int tileId, DateTime now) {
    if (status != GameStatus.playing) return TapResult.blocked;
    final tile = _tile(tileId);
    if (tile.removed || !isOpen(tile, tiles)) return TapResult.blocked;
    if (tile.ice > 0) return TapResult.frozen;

    final firstId = selectedId;
    if (firstId == null) {
      selectedId = tileId;
      return TapResult.selected;
    }
    if (firstId == tileId) {
      selectedId = null;
      return TapResult.deselected;
    }

    final first = _tile(firstId);
    selectedId = null;
    lastTried = (first.face, tile.face);

    final word = dictionary.findWord(first.face, tile.face);
    if (word == null) {
      mistakes++;
      combo = 0;
      _lastMatchAt = null;
      _loseTime(wrongPairPenalty.inMilliseconds);
      return TapResult.invalid;
    }
    if (!_canFinishWithout(first, tile)) return TapResult.neededElsewhere;

    combo = nextCombo(
      combo,
      _lastMatchAt == null ? null : now.difference(_lastMatchAt!),
    );
    _lastMatchAt = now;
    if (combo > bestCombo) bestCombo = combo;

    final gold =
        first.special == TileSpecial.gold || tile.special == TileSpecial.gold;
    final clocks = [
      first,
      tile,
    ].where((t) => t.special == TileSpecial.clock).length;
    final points = matchPoints(combo: combo, gold: gold);
    score += points;
    if (gold) goldMatches++;
    timeLeftMs += clocks * clockTileBonus.inMilliseconds;

    first.removed = true;
    tile.removed = true;
    found.add(word);
    hinted = null;
    lastMatch = MatchInfo(
      word: word,
      points: points,
      combo: combo,
      gold: gold,
      clock: clocks > 0,
    );
    for (final t in tiles) {
      if (!t.removed && t.ice > 0) t.ice--;
    }
    _checkBoard();
    return TapResult.matched;
  }

  /// Lights up two tiles that make a word. Costs 20 points.
  /// Returns null if there are no hints left or no moves.
  Move? hint() {
    if (status != GameStatus.playing || hintsLeft <= 0) return null;
    final moves = possibleMoves();
    if (moves.isEmpty) return null;
    hintsLeft--;
    hintsUsed++;
    score = (score - hintCost).clamp(0, score);
    hinted = moves.first;
    return hinted;
  }

  /// Re-deals the pieces on the tiles that are left. Works while playing
  /// and on the No Moves screen. Returns false if nothing changed.
  bool shuffle() {
    if (status != GameStatus.playing && status != GameStatus.noMoves) {
      return false;
    }
    if (shufflesLeft <= 0) return false;
    if (!reshuffle(tiles, dictionary, _rng)) return false;
    shufflesLeft--;
    selectedId = null;
    hinted = null;
    status = GameStatus.playing;
    _checkBoard();
    return true;
  }

  /// Called by PlayController about every 100 ms with the real time passed.
  void tick(int deltaMs) {
    if (status != GameStatus.playing) return;
    playedMs += deltaMs;
    _loseTime(deltaMs);
  }

  void pause() {
    if (status == GameStatus.playing) status = GameStatus.paused;
  }

  void resume() {
    if (status == GameStatus.paused) status = GameStatus.playing;
  }

  /// Answers the review question once. A right answer gives +100.
  bool answerReview(int index) {
    final q = review;
    if (q == null || reviewCorrect != null) return false;
    reviewCorrect = index == q.correctIndex;
    if (reviewCorrect!) {
      reviewPoints = reviewBonus;
      score += reviewBonus;
    }
    return reviewCorrect!;
  }

  // ---------- Rules ----------

  /// Every pair of pickable tiles that makes a word and keeps the board
  /// finishable. Empty = No Moves Left.
  List<Move> possibleMoves() {
    final open = pickableTiles(tiles);
    final moves = <Move>[];
    for (var i = 0; i < open.length; i++) {
      for (var j = i + 1; j < open.length; j++) {
        final word = dictionary.findWord(open[i].face, open[j].face);
        if (word != null && _canFinishWithout(open[i], open[j])) {
          moves.add(Move(open[i].id, open[j].id, word));
        }
      }
    }
    return moves;
  }

  /// After removing [a] and [b], can the board still be finished? The
  /// pieces left must pair into words, and the shape must still be
  /// clearable, so a shuffle can always rescue a stuck board.
  bool _canFinishWithout(Tile a, Tile b) {
    final left = [
      for (final t in tiles)
        if (!t.removed && !identical(t, a) && !identical(t, b)) t,
    ];
    return dictionary.canAllBePaired([for (final t in left) t.face]) &&
        canClearShape([for (final t in left) t.slot]);
  }

  void _loseTime(int ms) {
    timeLeftMs -= ms;
    if (timeLeftMs <= 0) {
      timeLeftMs = 0;
      status = GameStatus.timeUp;
      selectedId = null;
    }
  }

  void _checkBoard() {
    if (status != GameStatus.playing) return;
    if (_left.isEmpty) {
      _win();
      return;
    }
    if (possibleMoves().isNotEmpty) return;
    final iced = _left.where((t) => t.ice > 0).toList();
    if (iced.isNotEmpty) {
      for (final t in iced) {
        t.ice = 0;
      }
      if (possibleMoves().isNotEmpty) return;
    }
    status = GameStatus.noMoves;
    selectedId = null;
  }

  void _win() {
    status = GameStatus.won;
    selectedId = null;
    timeBonusPoints = timeBonus(Duration(milliseconds: timeLeftMs));
    score += timeBonusPoints;
    if (daily) {
      dailyBonusPoints = dailyBonus;
      score += dailyBonus;
    }
    review = _makeReview();
  }

  ReviewQuestion? _makeReview() {
    if (found.isEmpty) return null;
    final word = _rng.pick(found);
    final wrong = <String>{};
    for (final w in _rng.shuffled([..._reviewPool, ...found])) {
      if (w.meaning != word.meaning) wrong.add(w.meaning);
      if (wrong.length == 3) break;
    }
    final options = _rng.shuffled([word.meaning, ...wrong]);
    return ReviewQuestion(word, options, options.indexOf(word.meaning));
  }

  // ---------- Results ----------

  RoundResult result() => RoundResult(
    won: status == GameStatus.won,
    timeLimit: Duration(milliseconds: timeLimitMs),
    timeLeft: Duration(milliseconds: timeLeftMs),
    bestCombo: bestCombo,
    mistakes: mistakes,
    hintsUsed: hintsUsed,
    goldMatches: goldMatches,
  );

  int get stars => starsFor(result(), missions);

  GameSnapshot snapshot() {
    final hintIds = {
      if (hinted != null) ...[hinted!.a, hinted!.b],
    };
    return GameSnapshot(
      tiles: [
        for (final t in tiles)
          _view(t, isOpen(t, tiles), hintIds.contains(t.id)),
      ],
      status: status,
      score: score,
      combo: combo,
      timeLeftMs: timeLeftMs,
      timeLimitMs: timeLimitMs,
      pairsDone: pairsDone,
      pairsTotal: pairsTotal,
      hintsLeft: hintsLeft,
      shufflesLeft: shufflesLeft,
      selectedFace: selectedId == null ? null : _tile(selectedId!).face,
    );
  }

  TileView _view(Tile t, bool open, bool hinted) => TileView(
    id: t.id,
    slot: t.slot,
    face: t.face,
    removed: t.removed,
    ice: t.ice,
    special: t.special,
    open: open,
    selected: t.id == selectedId,
    hinted: hinted,
    hidden: fog && !open && !t.removed,
  );
}
