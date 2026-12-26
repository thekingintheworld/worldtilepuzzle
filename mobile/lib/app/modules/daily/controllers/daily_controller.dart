import 'package:get/get.dart';

import '../../../game/game_factory.dart';
import '../../../game/progress.dart';
import '../../../game/scoring.dart';
import '../../../routes/app_pages.dart';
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

  /// Today's board, the same for everyone (dailySeed).
  void playDaily() =>
      Get.toNamed(Routes.play, arguments: const PlayArgs.daily());

  /// A board from the learned words.
  void playQuick() =>
      Get.toNamed(Routes.play, arguments: const PlayArgs.quick());
}
