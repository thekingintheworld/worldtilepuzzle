import 'package:get/get.dart';

import '../../../data/content/layouts.dart';
import '../../../data/content/levels.dart';
import '../../../data/models/player.dart';
import '../../../game/game_factory.dart';
import '../../../game/models.dart';
import '../../../game/progress.dart';
import '../../../game/scoring.dart';
import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';

/// M4 Home: the player, the level to continue and the main menu.
class HomeController extends GetxController {
  HomeController(this._content, this._progress, this._auth);

  final ContentService _content;
  final ProgressService _progress;
  final AuthService _auth;

  bool get isGuest => _auth.isGuest;

  Player? get player => _auth.user.value;

  PlayerProgress get progress => _progress.progress.value;

  String get name => player?.name ?? 'Guest';

  String get initials => (player?.name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join()
      .toUpperCase();

  String get rankName => rankFor(progress.wordsLearned).name;

  int get stars => progress.totalStars;

  int get totalStars => _content.totalStars;

  /// The level the Continue card shows (the first one not cleared yet).
  LevelConfig get current =>
      currentLevel(_content.levels, progress) ?? _content.levels.first;

  String get currentTitle => 'Level ${current.level}: ${current.title}';

  /// "វប្បធម៌ និងសិល្បៈ · 12 word pairs"
  String get currentDetails {
    final km = levelTitlesKm[current.level];
    final pairs = layoutsById[current.layouts.first]?.pairs ?? 0;
    return [?km, '$pairs word pairs'].join(' · ');
  }

  int get dailyStreak => progress.dailyStreak(_progress.now());

  int get wordsLearned => progress.wordsLearned;

  int get totalWords => _content.words.length;

  void play() =>
      Get.toNamed(Routes.play, arguments: PlayArgs.level(current.level));

  void openLevels() => Get.offNamed(Routes.levels);

  void openDaily() => Get.toNamed(Routes.daily);

  void quickPlay() =>
      Get.toNamed(Routes.play, arguments: const PlayArgs.quick());

  void openVocabulary() => Get.offNamed(Routes.vocabulary);

  void openProfile() => Get.offNamed(Routes.profile);

  void logIn() => Get.toNamed(Routes.login);

  void openLeaderboard() => Get.toNamed(Routes.leaderboard);

  void openSettings() => Get.toNamed(Routes.settings);
}
