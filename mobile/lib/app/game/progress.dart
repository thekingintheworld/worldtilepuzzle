// A player's progress and the rules worked out from it: total stars,
// unlocking, the current level, words learned, daily streak.
// See GAME_LOGIC.md Part 6 (unlocking) and Part 8 (player progress).
//
// Plain Dart, no Flutter. Saving it (phone / server) is ProgressService's job.

import 'models.dart';

/// Best result on one level. The game always keeps the best.
class LevelProgress {
  final int stars;
  final int bestScore;

  const LevelProgress({required this.stars, required this.bestScore});
}

/// One word in the player's vocabulary.
class WordProgress {
  final DateTime firstFound;
  final int timesMatched;
  final bool favourite;

  const WordProgress({
    required this.firstFound,
    this.timesMatched = 1,
    this.favourite = false,
  });

  WordProgress copyWith({bool? favourite}) => WordProgress(
    firstFound: firstFound,
    timesMatched: timesMatched,
    favourite: favourite ?? this.favourite,
  );
}

class DailyProgress {
  /// The last day the Daily Challenge was played, or null if never.
  final DateTime? lastPlayed;
  final int streak;

  /// Best score on [lastPlayed].
  final int bestScore;

  const DailyProgress({this.lastPlayed, this.streak = 0, this.bestScore = 0});
}

/// Same shape for guests and users (GAME_LOGIC.md Part 8). Totals, rank and
/// unlocked levels are worked out from this, not saved separately.
class PlayerProgress {
  /// Level number → best result. Only levels played at least once.
  final Map<int, LevelProgress> levels;

  /// Word id → what we know about it. Only words found at least once.
  final Map<String, WordProgress> vocabulary;

  /// Achievement id → when it was earned.
  final Map<String, DateTime> achievements;

  final DailyProgress daily;

  /// Highest combo ever reached (0 = never matched).
  final int bestCombo;

  const PlayerProgress({
    this.levels = const {},
    this.vocabulary = const {},
    this.achievements = const {},
    this.daily = const DailyProgress(),
    this.bestCombo = 0,
  });

  static const empty = PlayerProgress();

  int starsOf(int level) => levels[level]?.stars ?? 0;

  /// Cleared = finished at least once (1 star or more).
  bool isCleared(int level) => starsOf(level) > 0;

  int get totalStars =>
      levels.values.fold(0, (sum, level) => sum + level.stars);

  int get levelsCleared => levels.values.where((l) => l.stars > 0).length;

  int get wordsLearned => vocabulary.length;

  bool hasAchievement(String id) => achievements.containsKey(id);

  /// The daily streak still counts if the player played today or yesterday.
  int dailyStreak(DateTime today) {
    final last = daily.lastPlayed;
    if (last == null) return 0;
    final daysAgo = _day(today).difference(_day(last)).inDays;
    return daysAgo <= 1 ? daily.streak : 0;
  }

  /// Today's best Daily Challenge score, or null if not played today.
  int? dailyBestToday(DateTime today) {
    final last = daily.lastPlayed;
    if (last == null || _day(last) != _day(today)) return null;
    return daily.bestScore;
  }

  /// Returns a copy with the favourite flag of [wordId] switched.
  /// Does nothing for a word that is not in the vocabulary.
  PlayerProgress toggleFavourite(String wordId) {
    final word = vocabulary[wordId];
    if (word == null) return this;
    return copyWith(
      vocabulary: {
        ...vocabulary,
        wordId: word.copyWith(favourite: !word.favourite),
      },
    );
  }

  /// Returns a copy with one finished round added (GAME_LOGIC.md Part 9.6).
  ///
  /// - Every word matched goes into the vocabulary, even in a lost round.
  /// - A won [level] keeps the best stars and the best score.
  /// - A won [isDaily] round updates the streak and today's best score.
  PlayerProgress withRound({
    required DateTime now,
    required List<String> wordIds,
    int bestCombo = 0,
    bool won = false,
    int? level,
    int stars = 0,
    int score = 0,
    bool isDaily = false,
  }) {
    final words = {...vocabulary};
    for (final id in wordIds) {
      final old = words[id];
      words[id] = old == null
          ? WordProgress(firstFound: now)
          : WordProgress(
              firstFound: old.firstFound,
              timesMatched: old.timesMatched + 1,
              favourite: old.favourite,
            );
    }

    var levels = this.levels;
    if (won && level != null) {
      final old = levels[level];
      levels = {
        ...levels,
        level: LevelProgress(
          stars: old == null || stars > old.stars ? stars : old.stars,
          bestScore: old == null || score > old.bestScore
              ? score
              : old.bestScore,
        ),
      };
    }

    var daily = this.daily;
    if (won && isDaily) {
      final last = daily.lastPlayed;
      final daysAgo = last == null
          ? null
          : _day(now).difference(_day(last)).inDays;
      daily = switch (daysAgo) {
        0 => DailyProgress(
          lastPlayed: now,
          streak: daily.streak,
          bestScore: score > daily.bestScore ? score : daily.bestScore,
        ),
        1 => DailyProgress(
          lastPlayed: now,
          streak: daily.streak + 1,
          bestScore: score,
        ),
        _ => DailyProgress(lastPlayed: now, streak: 1, bestScore: score),
      };
    }
    return copyWith(
      vocabulary: words,
      levels: levels,
      daily: daily,
      bestCombo: bestCombo > this.bestCombo ? bestCombo : this.bestCombo,
    );
  }

  PlayerProgress copyWith({
    Map<int, LevelProgress>? levels,
    Map<String, WordProgress>? vocabulary,
    Map<String, DateTime>? achievements,
    DailyProgress? daily,
    int? bestCombo,
  }) => PlayerProgress(
    levels: levels ?? this.levels,
    vocabulary: vocabulary ?? this.vocabulary,
    achievements: achievements ?? this.achievements,
    daily: daily ?? this.daily,
    bestCombo: bestCombo ?? this.bestCombo,
  );
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

// ---------- Unlocking (GAME_LOGIC.md Part 6) ----------

/// Why a level is still locked.
sealed class LevelLock {
  const LevelLock();
}

/// The level before it has not been cleared yet.
class NeedsLevel extends LevelLock {
  final int level;
  const NeedsLevel(this.level);
}

/// Not enough stars in total (levels 9–12 need 30).
class NeedsStars extends LevelLock {
  final int stars;
  const NeedsStars(this.stars);
}

/// Why [level] is locked, or null if it can be played.
///
/// The star rule is reported first, because it is the harder one to reach
/// (Level Select shows "Needs 30 ★" on all of levels 9–12).
LevelLock? lockOf(LevelConfig level, PlayerProgress progress) {
  if (progress.totalStars < level.minStars) return NeedsStars(level.minStars);
  final before = level.unlockAfterLevel;
  if (before != null && !progress.isCleared(before)) return NeedsLevel(before);
  return null;
}

bool isUnlocked(LevelConfig level, PlayerProgress progress) =>
    lockOf(level, progress) == null;

/// The level the player should play next: the first one that is unlocked
/// and not cleared yet. Null when every unlocked level is cleared.
LevelConfig? currentLevel(List<LevelConfig> levels, PlayerProgress progress) {
  for (final level in levels) {
    if (isUnlocked(level, progress) && !progress.isCleared(level.level)) {
      return level;
    }
  }
  return null;
}

// ---------- Achievements (GAME_LOGIC.md Part 5, idea 6) ----------

class Achievement {
  final String id;
  final String name;
  final String description;

  const Achievement(this.id, this.name, this.description);
}

const allAchievements = [
  Achievement('first25Words', 'First 25 Words', 'Learn 25 words'),
  Achievement('wordCollector', 'Word Collector', 'Learn 100 words'),
  Achievement('speedMatcher', 'Speed Matcher', 'Clear a board in under 60 s'),
  Achievement('onFire', 'On Fire', 'Reach a x3 combo'),
  Achievement('flawless', 'Flawless', 'No wrong pairs and no hints'),
  Achievement('everyDay', 'Every Day', 'Play 7 days in a row'),
  Achievement('starMaster', 'Star Master', 'Get all 36 stars'),
];
