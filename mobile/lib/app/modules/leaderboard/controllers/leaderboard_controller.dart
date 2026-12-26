import 'package:get/get.dart';

import '../../../data/models/player.dart';
import '../../../data/sample/sample_leaderboard.dart';
import '../../../game/progress.dart';
import '../../../game/scoring.dart';
import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/progress_service.dart';

/// M13 Leaderboard: top players by stars, then points.
///
/// Uses [sampleLeaderboard] plus the logged-in player for now.
/// TODO(SOKET): load GET /api/leaderboard instead of the sample players.
class LeaderboardController extends GetxController {
  LeaderboardController(
    this._progress,
    this._auth, {
    List<LeaderboardEntry>? others,
  }) : _others = others ?? sampleLeaderboard;

  final ProgressService _progress;
  final AuthService _auth;
  final List<LeaderboardEntry> _others;

  static const top = 50;

  bool get isGuest => _auth.isGuest;

  Player? get player => _auth.user.value;

  PlayerProgress get progress => _progress.progress.value;

  /// Points = the best scores of all levels added up.
  int get myPoints =>
      progress.levels.values.fold(0, (sum, l) => sum + l.bestScore);

  /// The player's own row, or null for guests (they are not on the board).
  LeaderboardEntry? get me => player == null
      ? null
      : LeaderboardEntry(
          player!.name,
          progress.totalStars,
          myPoints,
          isYou: true,
        );

  /// Everyone, best first: more stars, then more points.
  List<LeaderboardEntry> get ranked {
    final list = [..._others, ?me]
      ..sort((a, b) {
        final s = b.stars.compareTo(a.stars);
        return s != 0 ? s : b.points.compareTo(a.points);
      });
    return list.take(top).toList();
  }

  /// 1-based rank of the player, or null for guests.
  int? get myRank {
    if (isGuest) return null;
    final i = ranked.indexWhere((e) => e.isYou);
    return i < 0 ? null : i + 1;
  }

  String get rankName => rankFor(progress.wordsLearned).name;

  static String initials(String name) {
    final letters = name.replaceAll(RegExp(r'\s'), '');
    return (letters.length < 2 ? letters : letters.substring(0, 2))
        .toUpperCase();
  }

  void logIn() => Get.toNamed(Routes.login);
}
