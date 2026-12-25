import 'package:get/get.dart';

import '../../../game/progress.dart';
import '../../../game/scoring.dart';
import '../../../service/progress_service.dart';
import '../../../utils/format.dart';

/// M14 Daily Challenge / Quick Play.
///
/// - Daily Challenge: one board a day, the same for everyone (dailySeed),
///   +50 bonus, playing on days in a row builds a streak.
/// - Quick Play: a random board from the words the player has learned.
class DailyController extends GetxController {
  DailyController(this._progress);

  final ProgressService _progress;

  PlayerProgress get progress => _progress.progress.value;

  DateTime get today => _progress.now();

  String get dateText => formatLongDate(today);

  int get streak => progress.dailyStreak(today);

  int get bonus => dailyBonus;

  /// "1,120", or "–" if not played today.
  String get bestTodayText => switch (progress.dailyBestToday(today)) {
    null => '–',
    final score => formatNumber(score),
  };

  int get poolSize => progress.wordsLearned;

  bool get canQuickPlay => poolSize > 0;

  /// TODO(SEREYVATH): start the daily board (engine + Play screen M6).
  String playDaily() => 'Daily Challenge: the Play screen is coming soon';

  /// TODO(SEREYVATH): start a Quick Play board from the learned words.
  String playQuick() => 'Quick Play: the Play screen is coming soon';
}
