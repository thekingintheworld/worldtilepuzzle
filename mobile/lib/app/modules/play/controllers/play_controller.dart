import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/content/levels.dart';
import '../../../game/engine.dart';
import '../../../game/game_factory.dart';
import '../../../game/models.dart';
import '../../../game/progress.dart';
import '../../../game/random.dart';
import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';
import '../../../service/settings_service.dart';
import '../../../widgets/tile_tips.dart';

/// The card that slides up after two tiles are picked (M7).
enum FeedbackKind { matched, invalid, neededElsewhere }

class PlayFeedback {
  final FeedbackKind kind;
  final MatchInfo? match;
  final (String, String)? pieces;

  const PlayFeedback(this.kind, {this.match, this.pieces});
}

/// M6 Gameplay board + the overlays M7–M10 (GAME_LOGIC.md Part 9.6).
///
/// Owns one [GameEngine]. A 100 ms timer ticks the clock, measured with a
/// Stopwatch because timers drift. After every action the view gets a new
/// [GameSnapshot] through [snap].
class PlayController extends GetxController with WidgetsBindingObserver {
  PlayController(
    this._content,
    this._progress,
    this._auth, {
    PlayArgs? args,
    this.runTimer = true,
    Rng? rng,
    SettingsService? settings,
  }) : _settings = settings,
       args = args ?? const PlayArgs.level(1),
       _rng = rng ?? Rng(DateTime.now().microsecondsSinceEpoch);

  final ContentService _content;
  final ProgressService _progress;
  final AuthService _auth;
  final Rng _rng;

  /// For the first-time tips. Null = no tips (most tests).
  final SettingsService? _settings;

  /// Tests turn the timer off and call [tick] themselves.
  final bool runTimer;

  PlayArgs args;
  late GameEngine engine;
  late final Rx<GameSnapshot> snap;
  final feedback = Rxn<PlayFeedback>();

  /// Stars earned (only when won).
  final stars = 0.obs;

  /// A first-time special tile tip on screen (the game is paused).
  final tip = Rxn<TileTip>();
  final _tips = <TileTip>[];

  Timer? _timer;
  final _watch = Stopwatch();
  Timer? _feedbackTimer;

  /// Words of this round already passed to ProgressService.
  int _savedWords = 0;
  bool _savedWin = false;

  static const feedbackTime = Duration(milliseconds: 1600);

  bool get isGuest => _auth.isGuest;

  LevelConfig? get level =>
      args.mode == PlayMode.level ? _content.levelNumber(args.level) : null;

  String get title => switch (args.mode) {
    PlayMode.level => 'Level ${args.level}: ${level?.title ?? ''}',
    PlayMode.daily => 'Daily Challenge',
    PlayMode.quick => 'Quick Play',
  };

  String get subtitle => switch (args.mode) {
    PlayMode.level => levelTitlesKm[args.level] ?? '',
    PlayMode.daily => 'បញ្ហាប្រចាំថ្ងៃ',
    PlayMode.quick => 'លេងរហ័ស',
  };

  List<Mission> get missions => level?.missions ?? const [];

  /// The next level, if there is one and it is unlocked now.
  LevelConfig? get nextLevel {
    if (args.mode != PlayMode.level) return null;
    final next = _content.levelNumber(args.level + 1);
    if (next == null || !isUnlocked(next, _progress.progress.value)) {
      return null;
    }
    return next;
  }

  @override
  void onInit() {
    super.onInit();
    engine = _newEngine();
    snap = Rx<GameSnapshot>(engine.snapshot());
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    _queueTips();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _feedbackTimer?.cancel();
    super.onClose();
  }

  /// The game pauses by itself when the app goes to the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) pause();
  }

  GameEngine _newEngine() {
    final words = _content.words;
    final dict = _content.dictionary;
    return switch (args.mode) {
      PlayMode.level => startLevel(
        level!,
        allWords: words,
        dictionary: dict,
        rng: _rng,
      ),
      PlayMode.daily => startDaily(
        _progress.now(),
        allWords: words,
        dictionary: dict,
      ),
      PlayMode.quick => startQuickPlay(
        learned: [
          for (final id in _progress.progress.value.vocabulary.keys)
            if (_content.wordsById[id] != null) _content.wordsById[id]!,
        ],
        allWords: words,
        dictionary: dict,
        rng: _rng,
      ),
    };
  }

  // ---------- Clock ----------

  void _startTimer() {
    if (!runTimer) return;
    _timer?.cancel();
    _watch
      ..reset()
      ..start();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final ms = _watch.elapsedMilliseconds;
      _watch
        ..reset()
        ..start();
      tick(ms);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _watch.stop();
  }

  void tick(int ms) {
    engine.tick(ms);
    _update();
  }

  // ---------- Actions ----------

  void tapTile(int id) {
    final result = engine.tap(id, DateTime.now());
    switch (result) {
      case TapResult.matched:
        _show(PlayFeedback(FeedbackKind.matched, match: engine.lastMatch));
      case TapResult.invalid:
        _show(PlayFeedback(FeedbackKind.invalid, pieces: engine.lastTried));
      case TapResult.neededElsewhere:
        _show(
          PlayFeedback(FeedbackKind.neededElsewhere, pieces: engine.lastTried),
        );
      case TapResult.blocked ||
          TapResult.frozen ||
          TapResult.selected ||
          TapResult.deselected:
        break;
    }
    _update();
  }

  void _show(PlayFeedback f) {
    feedback.value = f;
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(feedbackTime, () => feedback.value = null);
  }

  void _hideFeedback() {
    _feedbackTimer?.cancel();
    feedback.value = null;
  }

  /// Returns a message for a snackbar if the hint could not be used.
  String? hint() {
    if (engine.hintsLeft <= 0) return 'No hints left';
    if (engine.hint() == null) return 'No moves to show';
    _update();
    return null;
  }

  String? shuffle() {
    if (engine.shufflesLeft <= 0) return 'No shuffles left';
    if (!engine.shuffle()) return 'This board cannot be shuffled';
    _hideFeedback();
    _update();
    return null;
  }

  void pause() {
    if (engine.status != GameStatus.playing) return;
    engine.pause();
    _stopTimer();
    _update();
  }

  void resume() {
    if (engine.status != GameStatus.paused || tip.value != null) return;
    engine.resume();
    _startTimer();
    _update();
  }

  void answerReview(int index) {
    if (engine.answerReview(index)) {
      // +100: save the better score (words were already saved).
      _progress.recordRound(
        wordIds: const [],
        won: true,
        level: args.mode == PlayMode.level ? args.level : null,
        stars: engine.stars,
        score: engine.score,
        isDaily: args.mode == PlayMode.daily,
      );
    }
    _update();
  }

  /// Retry / Replay / Restart: a new board for the same round.
  void restart() => _begin(args);

  void playNext() {
    final next = nextLevel;
    if (next != null) _begin(PlayArgs.level(next.level));
  }

  void exitHome() {
    _record();
    Get.offAllNamed(Routes.home);
  }

  void openLogin() => Get.toNamed(Routes.login);

  void _begin(PlayArgs next) {
    _record(); // words from a lost or quit round are kept
    args = next;
    _savedWords = 0;
    _savedWin = false;
    stars.value = 0;
    _hideFeedback();
    engine = _newEngine();
    _tips.clear();
    tip.value = null;
    _startTimer();
    _update();
    _queueTips();
  }

  // ---------- First-time tips (GAME_LOGIC Part 5) ----------

  /// Special tiles on this board the player has not seen a tip for yet.
  void _queueTips() {
    final settings = _settings;
    if (settings == null) return;
    final tiles = engine.tiles;
    _tips
      ..clear()
      ..addAll(
        [
          if (tiles.any((t) => t.special == TileSpecial.gold)) TileTip.gold,
          if (tiles.any((t) => t.special == TileSpecial.clock)) TileTip.clock,
          if (tiles.any((t) => t.ice > 0)) TileTip.ice,
          if (engine.fog) TileTip.fog,
        ].where((t) => !settings.seenTips.contains(t.name)),
      );
    _nextTip();
  }

  void _nextTip() {
    if (_tips.isEmpty) {
      tip.value = null;
      return;
    }
    tip.value = _tips.removeAt(0);
    engine.pause();
    _stopTimer();
    _update();
  }

  /// "Got it": the next tip, or back to the game.
  void dismissTip() {
    final shown = tip.value;
    if (shown == null) return;
    _settings?.seenTips.add(shown.name);
    _nextTip();
    if (tip.value == null) resume();
  }

  void openSettings() => Get.toNamed(Routes.settings);

  void _update() {
    snap.value = engine.snapshot();
    if (snap.value.isOver) {
      _stopTimer();
      _hideFeedback();
      if (engine.status == GameStatus.won) stars.value = engine.stars;
      _record();
    }
  }

  /// Passes the round to ProgressService: new words every time (a round
  /// can go on after No Moves + Shuffle), and a win only once.
  void _record() {
    final newWords = [for (final w in engine.found.skip(_savedWords)) w.id];
    final won = engine.status == GameStatus.won && !_savedWin;
    if (newWords.isEmpty && !won) return;
    _savedWords = engine.found.length;
    if (won) _savedWin = true;
    _progress.recordRound(
      wordIds: newWords,
      bestCombo: engine.bestCombo,
      won: won,
      level: args.mode == PlayMode.level ? args.level : null,
      stars: won ? engine.stars : 0,
      score: engine.score,
      isDaily: args.mode == PlayMode.daily,
    );
  }
}
