import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';
import 'package:khmer_word_mahjong/app/game/scoring.dart';

void main() {
  group('combo and points', () {
    test('GAME_LOGIC.md Part 4 example adds up to 410', () {
      var score = 0;
      var combo = nextCombo(0, null); // first match
      score += matchPoints(combo: combo, gold: false); // 40

      combo = nextCombo(combo, const Duration(seconds: 3)); // x2
      score += matchPoints(combo: combo, gold: false); // 80

      combo = nextCombo(combo, const Duration(seconds: 8)); // too slow, x1
      score += matchPoints(combo: combo, gold: false); // 40

      score += timeBonus(const Duration(seconds: 30)); // 150
      score += reviewBonus; // 100

      expect(score, 410);
    });

    test('combo goes x1 → x2 → x3 and never higher', () {
      const fast = Duration(seconds: 2);
      var combo = nextCombo(0, null);
      expect(combo, 1);
      combo = nextCombo(combo, fast);
      expect(combo, 2);
      combo = nextCombo(combo, fast);
      expect(combo, 3);
      combo = nextCombo(combo, fast);
      expect(combo, 3);
    });

    test('exactly 5 seconds still counts, 5.001 does not', () {
      expect(nextCombo(1, const Duration(seconds: 5)), 2);
      expect(nextCombo(1, const Duration(milliseconds: 5001)), 1);
    });

    test('after a wrong pair (combo 0) the next match starts at x1', () {
      expect(nextCombo(0, const Duration(seconds: 1)), 1);
    });

    test('gold doubles the points', () {
      expect(matchPoints(combo: 1, gold: true), 80);
      expect(matchPoints(combo: 3, gold: true), 240);
      expect(matchPoints(combo: 2, gold: false), 80);
    });

    test('time bonus is 5 per whole second left', () {
      expect(timeBonus(const Duration(seconds: 30, milliseconds: 900)), 150);
      expect(timeBonus(Duration.zero), 0);
      expect(timeBonus(const Duration(seconds: -2)), 0);
    });
  });

  group('missions and stars', () {
    const limit = Duration(minutes: 2);

    RoundResult result({
      bool won = true,
      Duration timeLeft = const Duration(seconds: 60),
      int bestCombo = 1,
      int mistakes = 0,
      int hintsUsed = 0,
      int goldMatches = 0,
    }) =>
        RoundResult(
          won: won,
          timeLimit: limit,
          timeLeft: timeLeft,
          bestCombo: bestCombo,
          mistakes: mistakes,
          hintsUsed: hintsUsed,
          goldMatches: goldMatches,
        );

    test('time left: 50% of 2:00 means 60 seconds or more', () {
      const m = TimeLeftMission(50);
      expect(isMissionDone(m, result(timeLeft: const Duration(seconds: 60))), isTrue);
      expect(isMissionDone(m, result(timeLeft: const Duration(seconds: 59))), isFalse);
    });

    test('no hints, combo, mistakes and gold missions', () {
      expect(isMissionDone(const NoHintsMission(), result(hintsUsed: 0)), isTrue);
      expect(isMissionDone(const NoHintsMission(), result(hintsUsed: 1)), isFalse);
      expect(isMissionDone(const ComboMission(3), result(bestCombo: 3)), isTrue);
      expect(isMissionDone(const ComboMission(3), result(bestCombo: 2)), isFalse);
      expect(isMissionDone(const MaxMistakesMission(1), result(mistakes: 1)), isTrue);
      expect(isMissionDone(const MaxMistakesMission(1), result(mistakes: 2)), isFalse);
      expect(isMissionDone(const GoldMatchesMission(2), result(goldMatches: 2)), isTrue);
      expect(isMissionDone(const GoldMatchesMission(2), result(goldMatches: 1)), isFalse);
    });

    // Level 1 missions: 50% time left · no hints
    const level1 = [TimeLeftMission(50), NoHintsMission()];

    test('stars = 1 for clearing + 1 per mission', () {
      expect(starsFor(result(), level1), 3);
      expect(starsFor(result(hintsUsed: 1), level1), 2);
      expect(
          starsFor(result(hintsUsed: 1, timeLeft: const Duration(seconds: 10)), level1),
          1);
    });

    test('a lost round gives 0 stars, even if missions look done', () {
      expect(starsFor(result(won: false), level1), 0);
    });
  });

  group('mission text', () {
    test('matches the level cards', () {
      expect(missionText(const TimeLeftMission(50)), 'Finish with 50% time left');
      expect(missionText(const NoHintsMission()), 'Finish without using a hint');
      expect(missionText(const ComboMission(3)), 'Reach a x3 combo');
      expect(missionText(const MaxMistakesMission(1)), 'At most 1 wrong pair');
      expect(missionText(const MaxMistakesMission(2)), 'At most 2 wrong pairs');
      expect(missionText(const GoldMatchesMission(1)), 'Make 1 gold match');
      expect(missionText(const GoldMatchesMission(2)), 'Make 2 gold matches');
    });
  });

  group('mission chip text (M5 cards)', () {
    test('matches the design', () {
      expect(missionShortText(const TimeLeftMission(50)), '50% time left');
      expect(missionShortText(const NoHintsMission()), 'No hints');
      expect(missionShortText(const ComboMission(2)), 'x2 combo');
      expect(missionShortText(const MaxMistakesMission(1)), '≤1 wrong pair');
      expect(missionShortText(const MaxMistakesMission(2)), '≤2 wrong pairs');
      expect(missionShortText(const MaxMistakesMission(0)), 'No wrong pairs');
      expect(missionShortText(const GoldMatchesMission(1)), '1 gold match');
      expect(missionShortText(const GoldMatchesMission(2)), '2 gold matches');
    });
  });

  group('ranks', () {
    test('one rank every 12 words', () {
      expect(rankFor(0).name, 'Beginner');
      expect(rankFor(11).name, 'Beginner');
      expect(rankFor(12).name, 'Syllable Spotter');
      expect(rankFor(24).name, 'Word Finder');
      expect(rankFor(36).name, 'Khmer Explorer');
    });

    test('Profile design: 28 words = Word Finder, 8 more to Khmer Explorer', () {
      final rank = rankFor(28);
      expect(rank.name, 'Word Finder');
      expect(rank.wordsToNext, 8);
      expect(rank.nextName, 'Khmer Explorer');
    });

    test('42 words is Khmer Explorer (admin + mobile designs)', () {
      expect(rankFor(42).name, 'Khmer Explorer');
    });

    test('the top rank has no next rank', () {
      final top = rankFor(120);
      expect(top.name, rankNames.last);
      expect(top.wordsToNext, isNull);
      expect(top.nextName, isNull);
      expect(rankFor(999).name, rankNames.last);
    });
  });
}
