// Sample data so the screens can be built and shown without the backend.
//
// - sampleWords: a few words from GAME_LOGIC.md and the designs. The real
//   list (~120 words) goes in data/content/words.dart (THEARO's task); then
//   ContentService uses it instead of this one.
// - demoPlayer / demoProgress: a logged-in player who has played a while,
//   seeded the first time the demo number logs in (see ProgressService).

import '../../game/models.dart';
import '../../game/progress.dart';
import '../models/player.dart';

const sampleWords = [
  WordEntry(
    id: 's01',
    word: 'សាលា',
    part1: 'សា',
    part2: 'លា',
    meaning: 'school',
    roman: 'saa-laa',
    tier: 1,
  ),
  WordEntry(
    id: 's02',
    word: 'ភាសា',
    part1: 'ភា',
    part2: 'សា',
    meaning: 'language',
    roman: 'phea-saa',
    tier: 1,
  ),
  WordEntry(
    id: 's03',
    word: 'ផ្លែឈើ',
    part1: 'ផ្លែ',
    part2: 'ឈើ',
    meaning: 'fruit',
    roman: 'phlae-chhəə',
    tier: 1,
  ),
  WordEntry(
    id: 's04',
    word: 'ដើមឈើ',
    part1: 'ដើម',
    part2: 'ឈើ',
    meaning: 'tree',
    roman: 'daəm-chhəə',
    tier: 1,
  ),
  WordEntry(
    id: 's05',
    word: 'កាត់',
    part1: 'ក',
    part2: 'ាត់',
    meaning: 'to cut',
    roman: 'kat',
    tier: 1,
  ),
  WordEntry(
    id: 's06',
    word: 'ទឹកដោះ',
    part1: 'ទឹក',
    part2: 'ដោះ',
    meaning: 'milk',
    roman: 'tʉk-dɑh',
    tier: 2,
  ),
  WordEntry(
    id: 's07',
    word: 'ទឹកភ្លៀង',
    part1: 'ទឹក',
    part2: 'ភ្លៀង',
    meaning: 'rainwater',
    roman: 'tʉk-phliəng',
    tier: 2,
  ),
  WordEntry(
    id: 's08',
    word: 'ទឹកស្អាត',
    part1: 'ទឹក',
    part2: 'ស្អាត',
    meaning: 'clean water',
    roman: 'tʉk-sʔaat',
    tier: 2,
  ),
  WordEntry(
    id: 's09',
    word: 'ប្រមូល',
    part1: 'ប្រ',
    part2: 'មូល',
    meaning: 'to collect, gather',
    roman: 'prɑ-mool',
    tier: 2,
  ),
  WordEntry(
    id: 's10',
    word: 'ប្រាប់',
    part1: 'ប្រ',
    part2: 'ាប់',
    meaning: 'to tell',
    roman: 'prap',
    tier: 2,
  ),
  WordEntry(
    id: 's11',
    word: 'សៀវភៅ',
    part1: 'សៀវ',
    part2: 'ភៅ',
    meaning: 'book',
    roman: 'siəv-phəv',
    tier: 2,
  ),
  WordEntry(
    id: 's12',
    word: 'វប្បធម៌',
    part1: 'វប្ប',
    part2: 'ធម៌',
    meaning: 'culture',
    roman: 'voap-pa-thoa',
    tier: 3,
  ),
];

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
      's09': WordProgress(
        firstFound: daysAgo(1),
        timesMatched: 3,
        favourite: true,
      ),
      's01': WordProgress(
        firstFound: daysAgo(9),
        timesMatched: 5,
        favourite: true,
      ),
      's03': WordProgress(firstFound: daysAgo(6), timesMatched: 2),
      's11': WordProgress(
        firstFound: daysAgo(4),
        timesMatched: 4,
        favourite: true,
      ),
      's12': WordProgress(firstFound: daysAgo(1)),
      's02': WordProgress(firstFound: daysAgo(9), timesMatched: 3),
      's04': WordProgress(firstFound: daysAgo(6), timesMatched: 2),
      's05': WordProgress(firstFound: daysAgo(8), timesMatched: 2),
      's06': WordProgress(firstFound: daysAgo(3)),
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
