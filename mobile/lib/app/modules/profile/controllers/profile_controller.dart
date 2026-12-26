import 'package:get/get.dart';

import '../../../data/models/player.dart';
import '../../../game/progress.dart';
import '../../../game/scoring.dart';
import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';

/// M12 Profile: rank, stats and achievements of the logged-in player.
class ProfileController extends GetxController {
  ProfileController(this._content, this._progress, this._auth);

  final ContentService _content;
  final ProgressService _progress;
  final AuthService _auth;

  bool get isGuest => _auth.isGuest;

  Player? get player => _auth.user.value;

  PlayerProgress get progress => _progress.progress.value;

  /// "DP" for "Demo Player".
  String get initials {
    final words = (player?.name ?? '').trim().split(RegExp(r'\s+'));
    return words
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join()
        .toUpperCase();
  }

  Rank get rank => rankFor(progress.wordsLearned);

  /// Words needed to reach the next rank (48 for Khmer Explorer → next),
  /// or null at the top rank.
  int? get nextRankAt => rank.wordsToNext == null
      ? null
      : progress.wordsLearned + rank.wordsToNext!;

  /// How full the rank bar is: words learned / words for the next rank.
  double get rankBar {
    final next = nextRankAt;
    return next == null ? 1 : progress.wordsLearned / next;
  }

  String get rankText {
    final next = rank.wordsToNext;
    if (next == null) return 'Top rank reached!';
    final n = progress.wordsLearned;
    return '$n / $nextRankAt – $next more word${next == 1 ? '' : 's'} to the next rank';
  }

  int get levelCount => _content.levels.length;

  int get dailyStreak => progress.dailyStreak(_progress.now());

  List<Achievement> get achievements => allAchievements;

  bool isEarned(Achievement a) => progress.hasAchievement(a.id);

  int get earnedCount => achievements.where(isEarned).length;

  void logOut() {
    _auth.logOut();
    Get.offAllNamed(Routes.login);
  }

  void logIn() => Get.toNamed(Routes.login);

  void register() => Get.toNamed(Routes.register);
}
