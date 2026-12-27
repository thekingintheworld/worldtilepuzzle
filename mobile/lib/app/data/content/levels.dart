// Levels 1–12, from GAME_LOGIC.md Part 6 (titles, groups, clock, missions,
// unlock rules). Layouts follow the table at the top of layouts.dart.
//
// TODO(THEARO): fill `words` with word ids from words.dart once the word list
// is ready (~10 words per level, groups that share pieces). Until then the
// levels have no words, so they can be shown on Level Select but not played.
//
// The special tile counts are a first guess: tune them when testing each
// level. A "2 gold matches" mission needs at least 2 gold tiles on the board.

import '../../game/models.dart';

const bundledLevels = <LevelConfig>[
  // ---------- Beginner (1–4) ----------
  LevelConfig(
    level: 1,
    title: 'Daily Greetings',
    group: LevelGroup.beginner,
    layouts: ['grid-8', 'split-8'],
    words: [],
    timeLimitSec: 120,
    spread: Spread.near,
    missions: [TimeLeftMission(50), NoHintsMission()],
  ),
  LevelConfig(
    level: 2,
    title: 'School & Study',
    group: LevelGroup.beginner,
    layouts: ['grid-10', 'pyramid-10'],
    words: [],
    timeLimitSec: 120,
    spread: Spread.near,
    missions: [TimeLeftMission(50), MaxMistakesMission(2)],
    unlockAfterLevel: 1,
  ),
  LevelConfig(
    level: 3,
    title: 'Food & Drink',
    group: LevelGroup.beginner,
    layouts: ['stack-12', 'bridge-12'],
    words: [],
    timeLimitSec: 120,
    missions: [ComboMission(2), NoHintsMission()],
    unlockAfterLevel: 2,
  ),
  LevelConfig(
    level: 4,
    title: 'Home & Friends',
    group: LevelGroup.beginner,
    layouts: ['stack-12', 'bridge-12'],
    words: [],
    timeLimitSec: 120,
    missions: [MaxMistakesMission(1), TimeLeftMission(40)],
    unlockAfterLevel: 3,
  ),

  // ---------- Intermediate (5–8) ----------
  LevelConfig(
    level: 5,
    title: 'City & Travel',
    group: LevelGroup.intermediate,
    layouts: ['stack-20', 'wide-20'],
    words: [],
    timeLimitSec: 180,
    specials: Specials(gold: 2),
    missions: [GoldMatchesMission(1), ComboMission(2)],
    unlockAfterLevel: 4,
  ),
  LevelConfig(
    level: 6,
    title: 'Technology',
    group: LevelGroup.intermediate,
    layouts: ['stack-20', 'wide-20'],
    words: [],
    timeLimitSec: 150,
    specials: Specials(gold: 3, clock: 2),
    missions: [TimeLeftMission(40), GoldMatchesMission(2)],
    unlockAfterLevel: 5,
  ),
  LevelConfig(
    level: 7,
    title: 'Nature & Weather',
    group: LevelGroup.intermediate,
    layouts: ['stack-20', 'wide-20'],
    words: [],
    timeLimitSec: 180,
    spread: Spread.far,
    specials: Specials(clock: 2, ice: 2),
    missions: [ComboMission(3), MaxMistakesMission(1)],
    unlockAfterLevel: 6,
  ),
  LevelConfig(
    level: 8,
    title: 'Culture & Arts',
    group: LevelGroup.intermediate,
    layouts: ['pyramid-24', 'wide-24'],
    words: [],
    timeLimitSec: 180,
    spread: Spread.far,
    specials: Specials(gold: 3, ice: 4),
    missions: [GoldMatchesMission(2), NoHintsMission()],
    unlockAfterLevel: 7,
  ),

  // ---------- Advanced (9–12): also need 30 stars ----------
  LevelConfig(
    level: 9,
    title: 'Literature I',
    group: LevelGroup.advanced,
    layouts: ['pyramid-24', 'wide-24'],
    words: [],
    timeLimitSec: 240,
    spread: Spread.far,
    specials: Specials(gold: 2, clock: 2, ice: 3),
    missions: [TimeLeftMission(40), ComboMission(3)],
    unlockAfterLevel: 8,
    minStars: 30,
  ),
  LevelConfig(
    level: 10,
    title: 'Literature II',
    group: LevelGroup.advanced,
    layouts: ['tower-28', 'wide-28'],
    words: [],
    timeLimitSec: 240,
    spread: Spread.far,
    specials: Specials(gold: 3, clock: 2, ice: 3),
    fog: true,
    missions: [MaxMistakesMission(2), GoldMatchesMission(2)],
    unlockAfterLevel: 9,
    minStars: 30,
  ),
  LevelConfig(
    level: 11,
    title: 'Literature III',
    group: LevelGroup.advanced,
    layouts: ['tower-28', 'wide-28'],
    words: [],
    timeLimitSec: 240,
    shuffles: 1,
    spread: Spread.far,
    specials: Specials(gold: 2, clock: 2, ice: 4),
    fog: true,
    missions: [ComboMission(3), NoHintsMission()],
    unlockAfterLevel: 10,
    minStars: 30,
  ),
  LevelConfig(
    level: 12,
    title: 'Master of Words',
    group: LevelGroup.advanced,
    layouts: ['wide-32', 'summit-32'],
    words: [],
    timeLimitSec: 270,
    hints: 2,
    shuffles: 1,
    spread: Spread.far,
    specials: Specials(gold: 3, clock: 2, ice: 4),
    fog: true,
    missions: [TimeLeftMission(30), MaxMistakesMission(1)],
    unlockAfterLevel: 11,
    minStars: 30,
  ),
];

/// Khmer titles shown under the English one (Home, Play screen).
///
/// Levels 1, 5 and 8 come from the designs. TODO(THEARO): check the others.
const levelTitlesKm = <int, String>{
  1: 'ការសួរសុខទុក្ខប្រចាំថ្ងៃ',
  2: 'សាលារៀន និងការសិក្សា',
  3: 'អាហារ និងភេសជ្ជៈ',
  4: 'ផ្ទះ និងមិត្តភក្តិ',
  5: 'ទីក្រុង និងការធ្វើដំណើរ',
  6: 'បច្ចេកវិទ្យា',
  7: 'ធម្មជាតិ និងអាកាសធាតុ',
  8: 'វប្បធម៌ និងសិល្បៈ',
  9: 'អក្សរសាស្ត្រ ១',
  10: 'អក្សរសាស្ត្រ ២',
  11: 'អក្សរសាស្ត្រ ៣',
  12: 'អ្នកជំនាញពាក្យ',
};
