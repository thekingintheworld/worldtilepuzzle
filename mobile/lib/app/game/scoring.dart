// Points, combo, missions, stars and ranks. See GAME_LOGIC.md Part 4.

import 'models.dart';

const matchBasePoints = 40;
const maxCombo = 3;

/// Match again within this time to grow the combo.
const comboWindow = Duration(seconds: 5);

const wrongPairPenalty = Duration(seconds: 3);
const clockTileBonus = Duration(seconds: 10);
const hintCost = 20;
const timeBonusPerSecond = 5;
const reviewBonus = 100;
const dailyBonus = 50;

/// One rank up every 12 words learned.
const wordsPerRank = 12;

/// The combo after a new match.
///
/// [sinceLastMatch] is the time since the previous match, or null if there
/// was none (or the combo was reset by a wrong pair).
/// Within 5 seconds: combo + 1 (never more than x3). Otherwise: back to 1.
int nextCombo(int combo, Duration? sinceLastMatch) {
  if (combo <= 0 || sinceLastMatch == null || sinceLastMatch > comboWindow) {
    return 1;
  }
  return combo >= maxCombo ? maxCombo : combo + 1;
}

/// Points for one match: 40 × combo, doubled if a gold tile was used.
int matchPoints({required int combo, required bool gold}) =>
    matchBasePoints * combo.clamp(1, maxCombo) * (gold ? 2 : 1);

/// Bonus for finishing: +5 for every whole second left.
int timeBonus(Duration timeLeft) =>
    timeLeft.isNegative ? 0 : timeLeft.inSeconds * timeBonusPerSecond;

/// What happened in one round, used to check missions and stars.
class RoundResult {
  final bool won;
  final Duration timeLimit;
  final Duration timeLeft;
  final int bestCombo;
  final int mistakes;
  final int hintsUsed;
  final int goldMatches;

  const RoundResult({
    required this.won,
    required this.timeLimit,
    required this.timeLeft,
    this.bestCombo = 0,
    this.mistakes = 0,
    this.hintsUsed = 0,
    this.goldMatches = 0,
  });
}

bool isMissionDone(Mission mission, RoundResult r) => switch (mission) {
      TimeLeftMission(:final percent) =>
        r.timeLeft.inMilliseconds * 100 >= percent * r.timeLimit.inMilliseconds,
      NoHintsMission() => r.hintsUsed == 0,
      ComboMission(:final reach) => r.bestCombo >= reach,
      MaxMistakesMission(:final max) => r.mistakes <= max,
      GoldMatchesMission(:final count) => r.goldMatches >= count,
    };

/// Stars for a round: 1 for clearing the level + 1 for each mission done.
/// A lost round gives 0 stars.
int starsFor(RoundResult r, List<Mission> missions) {
  if (!r.won) return 0;
  return 1 + missions.where((m) => isMissionDone(m, r)).length;
}

/// The text on a level card and the Level Complete screen.
String missionText(Mission mission) => switch (mission) {
      TimeLeftMission(:final percent) => 'Finish with $percent% time left',
      NoHintsMission() => 'Finish without using a hint',
      ComboMission(:final reach) => 'Reach a x$reach combo',
      MaxMistakesMission(:final max) => max == 0
          ? 'No wrong pairs'
          : 'At most $max wrong pair${max == 1 ? '' : 's'}',
      GoldMatchesMission(:final count) =>
        'Make $count gold match${count == 1 ? '' : 'es'}',
    };

/// The short text on a mission chip (Level Select cards).
String missionShortText(Mission mission) => switch (mission) {
      TimeLeftMission(:final percent) => '$percent% time left',
      NoHintsMission() => 'No hints',
      ComboMission(:final reach) => 'x$reach combo',
      MaxMistakesMission(:final max) => max == 0
          ? 'No wrong pairs'
          : '≤$max wrong pair${max == 1 ? '' : 's'}',
      GoldMatchesMission(:final count) =>
        '$count gold match${count == 1 ? '' : 'es'}',
    };

/// Rank names, one every 12 words.
///
/// The first 4 come from GAME_LOGIC.md and the designs. The rest are
/// suggestions (we have 120 words = 10 ranks). The team can rename them.
const rankNames = [
  'Beginner', //           0–11 words
  'Syllable Spotter', //  12–23
  'Word Finder', //       24–35
  'Khmer Explorer', //    36–47
  'Word Collector', //    48–59  (suggested)
  'Story Reader', //      60–71  (suggested)
  'Sentence Builder', //  72–83  (suggested)
  'Word Keeper', //       84–95  (suggested)
  'Khmer Scholar', //     96–107 (suggested)
  'Khmer Master', //     108+    (suggested)
];

class Rank {
  /// 0 = Beginner
  final int index;
  final String name;

  /// Words still needed for the next rank, or null at the top rank.
  final int? wordsToNext;

  /// Name of the next rank, or null at the top rank.
  final String? nextName;

  const Rank(this.index, this.name, this.wordsToNext, this.nextName);
}

/// The rank for a number of words learned.
/// Profile shows: "Word Finder · 8 more words to Khmer Explorer".
Rank rankFor(int wordsLearned) {
  final index = (wordsLearned < 0 ? 0 : wordsLearned ~/ wordsPerRank)
      .clamp(0, rankNames.length - 1);
  final isTop = index == rankNames.length - 1;
  return Rank(
    index,
    rankNames[index],
    isTop ? null : (index + 1) * wordsPerRank - wordsLearned,
    isTop ? null : rankNames[index + 1],
  );
}
