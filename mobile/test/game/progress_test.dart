import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/data/content/levels.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';
import 'package:khmer_word_mahjong/app/game/progress.dart';

PlayerProgress withStars(Map<int, int> stars) => PlayerProgress(
  levels: {
    for (final MapEntry(:key, :value) in stars.entries)
      key: LevelProgress(stars: value, bestScore: 100),
  },
);

LevelConfig level(int n) => bundledLevels.firstWhere((l) => l.level == n);

void main() {
  group('totals', () {
    test('empty progress has nothing', () {
      const p = PlayerProgress.empty;
      expect(p.totalStars, 0);
      expect(p.levelsCleared, 0);
      expect(p.wordsLearned, 0);
      expect(p.starsOf(1), 0);
      expect(p.isCleared(1), isFalse);
    });

    test('adds up stars and cleared levels', () {
      final p = withStars({1: 3, 2: 2, 3: 0});
      expect(p.totalStars, 5);
      expect(p.levelsCleared, 2, reason: '0 stars = not cleared');
      expect(p.isCleared(3), isFalse);
    });
  });

  group('unlocking (GAME_LOGIC Part 6)', () {
    test('level 1 is always open', () {
      expect(isUnlocked(level(1), PlayerProgress.empty), isTrue);
    });

    test('a level opens when the one before is cleared', () {
      expect(lockOf(level(2), PlayerProgress.empty), isA<NeedsLevel>());
      expect((lockOf(level(2), PlayerProgress.empty) as NeedsLevel).level, 1);
      expect(isUnlocked(level(2), withStars({1: 1})), isTrue);
    });

    test('levels 9–12 also need 30 stars', () {
      // 8 levels cleared but only 18 stars.
      final p = withStars({1: 3, 2: 3, 3: 3, 4: 3, 5: 2, 6: 2, 7: 1, 8: 1});
      expect(p.totalStars, 18);
      final lock = lockOf(level(9), p);
      expect(lock, isA<NeedsStars>());
      expect((lock as NeedsStars).stars, 30);

      final enough = withStars({
        1: 3,
        2: 3,
        3: 3,
        4: 3,
        5: 3,
        6: 3,
        7: 3,
        8: 3,
        9: 3,
        10: 3,
      });
      expect(enough.totalStars, 30);
      expect(isUnlocked(level(9), enough), isTrue);
    });

    test('the star rule is reported before the level rule', () {
      expect(lockOf(level(12), PlayerProgress.empty), isA<NeedsStars>());
    });

    test('with 30 stars, a level still needs the one before it', () {
      final p = withStars({
        1: 3,
        2: 3,
        3: 3,
        4: 3,
        5: 3,
        6: 3,
        7: 3,
        8: 3,
        9: 3,
        10: 3,
      });
      final lock = lockOf(level(12), p);
      expect(lock, isA<NeedsLevel>());
      expect((lock as NeedsLevel).level, 11);
    });

    test('current level = first unlocked level not cleared', () {
      expect(currentLevel(bundledLevels, PlayerProgress.empty)?.level, 1);
      expect(currentLevel(bundledLevels, withStars({1: 3, 2: 1}))?.level, 3);
      // Levels 1–8 cleared with 18 stars: 9 is locked by stars, so none.
      final stuck = withStars({1: 3, 2: 3, 3: 3, 4: 3, 5: 2, 6: 2, 7: 1, 8: 1});
      expect(currentLevel(bundledLevels, stuck), isNull);
    });
  });

  group('daily', () {
    final today = DateTime(2026, 12, 26, 15);

    PlayerProgress playedOn(DateTime day) => PlayerProgress(
      daily: DailyProgress(lastPlayed: day, streak: 4, bestScore: 900),
    );

    test('the streak counts if played today or yesterday', () {
      expect(playedOn(DateTime(2026, 12, 26, 8)).dailyStreak(today), 4);
      expect(playedOn(DateTime(2026, 12, 25, 23)).dailyStreak(today), 4);
    });

    test('the streak is lost after a missed day', () {
      expect(playedOn(DateTime(2026, 12, 24, 23)).dailyStreak(today), 0);
      expect(PlayerProgress.empty.dailyStreak(today), 0);
    });

    test('best score today only if played today', () {
      expect(playedOn(DateTime(2026, 12, 26, 1)).dailyBestToday(today), 900);
      expect(playedOn(DateTime(2026, 12, 25)).dailyBestToday(today), isNull);
      expect(PlayerProgress.empty.dailyBestToday(today), isNull);
    });
  });

  group('favourites', () {
    final p = PlayerProgress(
      vocabulary: {'w1': WordProgress(firstFound: DateTime(2026, 12, 1))},
    );

    test('toggles a word and keeps the rest', () {
      final once = p.toggleFavourite('w1');
      expect(once.vocabulary['w1']!.favourite, isTrue);
      expect(once.vocabulary['w1']!.firstFound, DateTime(2026, 12, 1));
      expect(once.toggleFavourite('w1').vocabulary['w1']!.favourite, isFalse);
      expect(p.vocabulary['w1']!.favourite, isFalse, reason: 'not changed');
    });

    test('ignores a word that is not learned', () {
      expect(identical(p.toggleFavourite('nope'), p), isTrue);
    });
  });

  group('withRound (recording a round)', () {
    final now = DateTime(2026, 12, 26, 10);

    test('words go into the vocabulary even when the round is lost', () {
      final p = PlayerProgress.empty.withRound(now: now, wordIds: ['a', 'b']);
      expect(p.wordsLearned, 2);
      expect(p.vocabulary['a']!.firstFound, now);
      expect(p.levels, isEmpty);
    });

    test('a word matched again counts up and keeps its favourite', () {
      final p = PlayerProgress(
        vocabulary: {
          'a': WordProgress(firstFound: DateTime(2026, 12, 1), favourite: true),
        },
      ).withRound(now: now, wordIds: ['a', 'a']);
      expect(p.vocabulary['a']!.timesMatched, 3);
      expect(p.vocabulary['a']!.favourite, isTrue);
      expect(p.vocabulary['a']!.firstFound, DateTime(2026, 12, 1));
    });

    test('a level keeps the best stars and the best score', () {
      var p = PlayerProgress.empty.withRound(
        now: now,
        wordIds: [],
        won: true,
        level: 1,
        stars: 3,
        score: 300,
      );
      p = p.withRound(
        now: now,
        wordIds: [],
        won: true,
        level: 1,
        stars: 1,
        score: 500,
      );
      expect(p.starsOf(1), 3);
      expect(p.levels[1]!.bestScore, 500);
    });

    test('a lost level is not cleared', () {
      final p = PlayerProgress.empty.withRound(
        now: now,
        wordIds: [],
        level: 1,
        stars: 0,
        score: 90,
      );
      expect(p.isCleared(1), isFalse);
    });

    test('daily: yesterday +1 streak, today keeps it, a gap starts at 1', () {
      final yesterday = PlayerProgress(
        daily: DailyProgress(
          lastPlayed: DateTime(2026, 12, 25),
          streak: 4,
          bestScore: 900,
        ),
      );
      final p = yesterday.withRound(
        now: now,
        wordIds: [],
        won: true,
        isDaily: true,
        score: 600,
      );
      expect(p.dailyStreak(now), 5);
      expect(p.dailyBestToday(now), 600);
      final again = p.withRound(
        now: now,
        wordIds: [],
        won: true,
        isDaily: true,
        score: 800,
      );
      expect(again.dailyStreak(now), 5);
      expect(again.dailyBestToday(now), 800);
      final later = again.withRound(
        now: DateTime(2026, 12, 30),
        wordIds: [],
        won: true,
        isDaily: true,
      );
      expect(later.daily.streak, 1);
    });

    test('best combo only goes up', () {
      final p = const PlayerProgress(
        bestCombo: 3,
      ).withRound(now: now, wordIds: [], bestCombo: 2);
      expect(p.bestCombo, 3);
    });
  });

  test('7 achievements with unique ids', () {
    expect(allAchievements, hasLength(7));
    expect(allAchievements.map((a) => a.id).toSet(), hasLength(7));
  });
}
