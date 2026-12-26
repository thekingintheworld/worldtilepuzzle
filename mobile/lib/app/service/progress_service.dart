import 'package:get/get.dart';

import '../data/sample/sample_data.dart';
import '../game/progress.dart';
import 'auth_service.dart';

/// Holds the progress of whoever is playing (GAME_LOGIC.md Part 9.6).
///
/// Each profile (the guest, and each user) has its own progress, so logging
/// out and back in does not mix them up. For now it lives in memory and the
/// demo player starts with [demoProgress].
///
/// Next step (Progress task): save it on the phone, record level results,
/// words found, achievements and the daily streak.
class ProgressService extends GetxService {
  ProgressService(this._auth, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;

  final AuthService _auth;

  /// The current time. Tests pass a fixed clock.
  final DateTime Function() now;

  final _byProfile = <String, PlayerProgress>{};

  late final progress = Rx<PlayerProgress>(_load());

  @override
  void onInit() {
    super.onInit();
    ever(_auth.user, (_) => progress.value = _load());
  }

  String get _profile => _auth.user.value?.contact ?? 'guest';

  PlayerProgress _load() => _byProfile.putIfAbsent(
    _profile,
    () => _auth.isGuest ? PlayerProgress.empty : demoProgress(now()),
  );

  void _save(PlayerProgress next) {
    _byProfile[_profile] = next;
    progress.value = next;
  }

  /// Adds a finished (or abandoned) round. Called once per round by
  /// PlayController. TODO(Progress task): also save it on the phone and
  /// check achievements.
  void recordRound({
    required List<String> wordIds,
    int bestCombo = 0,
    bool won = false,
    int? level,
    int stars = 0,
    int score = 0,
    bool isDaily = false,
  }) => _save(
    progress.value.withRound(
      now: now(),
      wordIds: wordIds,
      bestCombo: bestCombo,
      won: won,
      level: level,
      stars: stars,
      score: score,
      isDaily: isDaily,
    ),
  );

  /// Register: the guest's progress becomes the new account's progress
  /// (call it before signing in), and the guest starts fresh.
  void moveGuestTo(String contact) {
    _byProfile[contact] = _byProfile['guest'] ?? PlayerProgress.empty;
    _byProfile['guest'] = PlayerProgress.empty;
  }

  void toggleFavourite(String wordId) =>
      _save(progress.value.toggleFavourite(wordId));
}
