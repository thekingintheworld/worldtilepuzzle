import 'dart:convert';

import 'package:get/get.dart';

import '../data/sample/sample_data.dart';
import '../game/progress.dart';
import 'auth_service.dart';
import 'local_store.dart';

/// Holds the progress of whoever is playing (GAME_LOGIC.md Part 9.6).
///
/// Each profile (the guest, and each user) has its own progress, so logging
/// out and back in does not mix them up. Every change is saved on the phone
/// right away, so closing the app loses nothing, guests included.
///
/// The demo player starts with [demoProgress] the first time.
/// TODO(SOKET): for users, also send results to the server and keep the
/// best of phone and server.
class ProgressService extends GetxService {
  ProgressService(this._auth, {DateTime Function()? clock, LocalStore? store})
    : now = clock ?? DateTime.now,
      _store = store ?? MemoryStore();

  final AuthService _auth;
  final LocalStore _store;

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

  /// Where a profile's progress is saved on the phone.
  static String keyOf(String profile) => 'progress:$profile';

  PlayerProgress _load() =>
      _byProfile.putIfAbsent(_profile, () => _read(_profile) ?? _start());

  /// What a profile starts with when nothing is saved yet.
  PlayerProgress _start() => _profile == demoPlayer.contact
      ? demoProgress(now())
      : PlayerProgress.empty;

  /// The saved progress, or null if there is none (or it can't be read).
  PlayerProgress? _read(String profile) {
    final text = _store.read(keyOf(profile));
    if (text == null) return null;
    try {
      return PlayerProgress.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      // A broken save should never stop the game from opening.
      return null;
    }
  }

  void _write(String profile, PlayerProgress value) {
    _byProfile[profile] = value;
    _store.write(keyOf(profile), jsonEncode(value.toJson()));
  }

  void _save(PlayerProgress next) {
    _write(_profile, next);
    progress.value = next;
  }

  /// Adds the words and result of a round. PlayController calls it when new
  /// words are matched and once when the round is won. TODO: achievements.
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
    _write(
      contact,
      _byProfile['guest'] ?? _read('guest') ?? PlayerProgress.empty,
    );
    _write('guest', PlayerProgress.empty);
  }

  void toggleFavourite(String wordId) =>
      _save(progress.value.toggleFavourite(wordId));
}
