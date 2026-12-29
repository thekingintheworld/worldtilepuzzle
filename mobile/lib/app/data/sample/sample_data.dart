// Sample data so the screens can be shown without the backend.
//
// - demoPlayer / demoProgress: a logged-in player who has played a while,
//   seeded the first time the demo number logs in (see ProgressService).
//   The words are ids from data/content/words.dart.

import '../../game/progress.dart';
import '../models/player.dart';

const demoPlayer = Player(name: 'Demo Player', contact: '+855 12 345 678');

/// Levels 1–4 with 3 stars, 5–7 with 2 stars (18 stars), so Level 8 is the
/// current level and 9–12 still need 30 stars. Same as the M5 design.
PlayerProgress demoProgress(DateTime now) {
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));

  return PlayerProgress(
    levels: const {
      1: LevelProgress(stars: 3, bestScore: 620),
      2: LevelProgress(stars: 3, bestScore: 780),
      3: LevelProgress(stars: 3, bestScore: 910),
      4: LevelProgress(stars: 3, bestScore: 960),
      5: LevelProgress(stars: 2, bestScore: 1350),
      6: LevelProgress(stars: 2, bestScore: 1180),
      7: LevelProgress(stars: 2, bestScore: 1420),
    },
    vocabulary: {
      'w030': WordProgress(
        firstFound: daysAgo(1),
        timesMatched: 3,
        favourite: true,
      ),
      'w014': WordProgress(
        firstFound: daysAgo(9),
        timesMatched: 5,
        favourite: true,
      ),
      'w033': WordProgress(firstFound: daysAgo(6), timesMatched: 2),
      'w015': WordProgress(
        firstFound: daysAgo(4),
        timesMatched: 4,
        favourite: true,
      ),
      'w117': WordProgress(firstFound: daysAgo(1)),
      'w023': WordProgress(firstFound: daysAgo(9), timesMatched: 3),
      'w098': WordProgress(firstFound: daysAgo(6), timesMatched: 2),
      'w013': WordProgress(firstFound: daysAgo(8), timesMatched: 2),
      'w034': WordProgress(firstFound: daysAgo(3)),
    },
    achievements: {
      'speedMatcher': daysAgo(7),
      'onFire': daysAgo(5),
      'everyDay': daysAgo(2),
    },
    daily: DailyProgress(lastPlayed: now, streak: 5, bestScore: 1120),
    bestCombo: 3,
  );
}
