import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/game/models.dart';

void main() {
  group('LevelConfig.fromJson', () {
    // Level 7 as the API / database will send it (GAME_LOGIC.md Part 8)
    final level7Json = <String, dynamic>{
      'level': 7,
      'title': 'Nature & Weather',
      'group': 'intermediate',
      'layouts': ['stack-20', 'wide-20'],
      'words': ['w028', 'w029', 'w030'],
      'timeLimitSec': 180,
      'hints': 3,
      'shuffles': 2,
      'specials': {'ice': 2, 'clock': 2},
      'fog': false,
      'spread': 'far',
      'missions': [
        {'kind': 'combo', 'reach': 3},
        {'kind': 'maxMistakes', 'max': 1},
      ],
      'unlockAfterLevel': 6,
      'minStars': 0,
    };

    test('reads every field', () {
      final l = LevelConfig.fromJson(level7Json);
      expect(l.level, 7);
      expect(l.title, 'Nature & Weather');
      expect(l.group, LevelGroup.intermediate);
      expect(l.layouts, ['stack-20', 'wide-20']);
      expect(l.timeLimitSec, 180);
      expect(l.specials.ice, 2);
      expect(l.specials.clock, 2);
      expect(l.specials.gold, 0);
      expect(l.spread, Spread.far);
      expect(l.missions[0], isA<ComboMission>().having((m) => m.reach, 'reach', 3));
      expect(l.missions[1], isA<MaxMistakesMission>().having((m) => m.max, 'max', 1));
      expect(l.unlockAfterLevel, 6);
    });

    test('missing optional fields get defaults', () {
      final l = LevelConfig.fromJson({
        'level': 1,
        'title': 'Daily Greetings',
        'group': 'beginner',
        'layouts': ['grid-8'],
        'words': ['w001'],
        'timeLimitSec': 120,
        'missions': [
          {'kind': 'timeLeft', 'percent': 50},
          {'kind': 'noHints'},
        ],
      });
      expect(l.hints, 3);
      expect(l.shuffles, 2);
      expect(l.specials.total, 0);
      expect(l.fog, isFalse);
      expect(l.spread, Spread.any);
      expect(l.unlockAfterLevel, isNull);
      expect(l.minStars, 0);
    });
  });

  test('an unknown mission kind is an error', () {
    expect(() => Mission.fromJson({'kind': 'flyToTheMoon'}),
        throwsFormatException);
  });

  test('WordEntry.fromJson', () {
    final w = WordEntry.fromJson({
      'id': 'w004',
      'word': 'សាលា',
      'part1': 'សា',
      'part2': 'លា',
      'meaning': 'school',
      'roman': 'saa-laa',
      'tier': 1,
    });
    expect(w.word, 'សាលា');
    expect(w.part1 + w.part2, w.word);
  });
}
