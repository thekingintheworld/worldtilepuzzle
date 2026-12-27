import 'package:get/get.dart';

import '../../../game/game_factory.dart';
import '../../../game/models.dart';
import '../../../game/progress.dart';
import '../../../routes/app_pages.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';

/// One section of Level Select: "Beginner (1–4)".
class LevelGroupInfo {
  final LevelGroup group;
  final String title;
  final List<LevelConfig> levels;

  const LevelGroupInfo(this.group, this.title, this.levels);
}

/// M5 Level Select: the 12 levels in 3 groups, with stars and locks.
class LevelSelectController extends GetxController {
  LevelSelectController(this._content, this._progress);

  final ContentService _content;
  final ProgressService _progress;

  List<LevelConfig> get levels => _content.levels;

  Rx<PlayerProgress> get progress => _progress.progress;

  int get maxStars => _content.totalStars;

  late final List<LevelGroupInfo> groups = [
    for (final group in LevelGroup.values)
      if (levels.any((l) => l.group == group))
        _groupInfo(group, levels.where((l) => l.group == group).toList()),
  ];

  static LevelGroupInfo _groupInfo(LevelGroup group, List<LevelConfig> list) {
    final name = switch (group) {
      LevelGroup.beginner => 'Beginner',
      LevelGroup.intermediate => 'Intermediate',
      LevelGroup.advanced => 'Advanced',
    };
    return LevelGroupInfo(
      group,
      '$name (${list.first.level}–${list.last.level})',
      list,
    );
  }

  LevelConfig? get current => currentLevel(levels, progress.value);

  LevelLock? lockFor(LevelConfig level) => lockOf(level, progress.value);

  int starsOf(LevelConfig level) => progress.value.starsOf(level.level);

  int groupStars(LevelGroupInfo group) =>
      group.levels.fold(0, (sum, l) => sum + starsOf(l));

  /// A group is locked when none of its levels can be played yet.
  /// Returns why (the lock of its first level), or null if it is open.
  LevelLock? groupLock(LevelGroupInfo group) =>
      group.levels.every((l) => lockFor(l) != null)
      ? lockFor(group.levels.first)
      : null;

  static String lockText(LevelLock lock) => switch (lock) {
    NeedsStars(:final stars) => 'Needs $stars ★',
    NeedsLevel(:final level) => 'Clear level $level',
  };

  /// What happens when a level card is tapped: opens the Play screen, or
  /// returns why the level is locked (shown in a snack bar).
  String? open(LevelConfig level) {
    final lock = lockFor(level);
    if (lock != null) {
      return switch (lock) {
        NeedsStars(:final stars) =>
          'Level ${level.level} is locked: you need $stars ★ in total',
        NeedsLevel(:final level) => 'Clear level $level to unlock this one',
      };
    }
    Get.toNamed(Routes.play, arguments: PlayArgs.level(level.level));
    return null;
  }
}
