import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_word_mahjong/app/data/content/words.dart';
import 'package:khmer_word_mahjong/app/data/content/layouts.dart';
import 'package:khmer_word_mahjong/app/data/content/levels.dart';
import 'package:khmer_word_mahjong/app/game/dictionary.dart';
import 'package:khmer_word_mahjong/app/game/engine.dart';
import 'package:khmer_word_mahjong/app/game/game_factory.dart';
import 'package:khmer_word_mahjong/app/game/generator.dart' show iceMatches;
import 'package:khmer_word_mahjong/app/game/models.dart';
import 'package:khmer_word_mahjong/app/game/random.dart';
import 'package:khmer_word_mahjong/app/game/scoring.dart';

import 'fixtures.dart';

// Tile ids on the Part 3 board
const a = 0, b = 1, c = 2, d = 3, e = 4, f = 5;

final t0 = DateTime(2026, 12, 26, 10);
DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

void main() {
  final dict = Dictionary(testWords);

  GameEngine engineFor(
    List<Tile> tiles, {
    Dictionary? dictionary,
    int timeSec = 120,
    bool daily = false,
    bool fog = false,
    int hints = 3,
    int shuffles = 2,
    List<Mission> missions = const [],
  }) => GameEngine(
    tiles: tiles,
    dictionary: dictionary ?? dict,
    timeLimitMs: timeSec * 1000,
    rng: Rng(7),
    daily: daily,
    fog: fog,
    hintsLeft: hints,
    shufflesLeft: shuffles,
    missions: missions,
    reviewPool: testWords,
  );

  /// Four tiles, each in its own row, so all of them are open.
  List<Tile> column(List<String> faces) => [
    for (var i = 0; i < faces.length; i++)
      Tile(id: i, slot: Slot(0, i * 2, 0), face: faces[i]),
  ];

  /// Taps two tiles, one second apart by default.
  TapResult pair(GameEngine g, int x, int y, [int second = 0]) {
    g.tap(x, at(second));
    return g.tap(y, at(second));
  }

  group('tapping', () {
    test('a locked tile is blocked', () {
      final g = engineFor(part3Board());
      expect(g.tap(b, t0), TapResult.blocked);
      expect(g.tap(d, t0), TapResult.blocked);
      expect(g.selectedId, isNull);
    });

    test('tap selects, tap again deselects', () {
      final g = engineFor(part3Board());
      expect(g.tap(a, t0), TapResult.selected);
      expect(g.snapshot().selectedFace, 'ប្រ');
      expect(g.tap(a, t0), TapResult.deselected);
      expect(g.selectedId, isNull);
    });

    test('a word removes both tiles and saves the word', () {
      final g = engineFor(part3Board());
      expect(pair(g, a, f), TapResult.matched);
      expect(g.tiles[a].removed && g.tiles[f].removed, isTrue);
      expect(g.found.single.word, 'ប្រាប់');
      expect(g.score, 40);
      expect(g.lastMatch!.points, 40);
      expect(g.pairsDone, 1);
    });

    test('tap order does not matter', () {
      final g = engineFor(part3Board());
      expect(pair(g, f, a), TapResult.matched);
    });

    test('not a word: −3 s, a mistake, combo reset, nothing removed', () {
      final g2 = engineFor(column(['សា', 'មូល', 'ប្រ', 'លា']));
      expect(pair(g2, 0, 1), TapResult.invalid);
      expect(g2.mistakes, 1);
      expect(g2.combo, 0);
      expect(g2.timeLeftMs, 117000);
      expect(g2.tiles.where((t) => t.removed), isEmpty);
      expect(g2.lastTried, ('សា', 'មូល'));
    });

    test('needed elsewhere: a real word that would ruin the board', () {
      final d2 = Dictionary([
        ...testWords,
        const WordEntry(
          id: 'w9',
          word: 'កាប់',
          part1: 'ក',
          part2: 'ាប់',
          meaning: 'to chop',
          roman: 'kap',
          tier: 1,
        ),
      ]);
      // ប្រ + ាប់ is a word, but then មូល + ក can't pair.
      final g = engineFor(column(['ប្រ', 'ាប់', 'មូល', 'ក']), dictionary: d2);
      expect(pair(g, 0, 1), TapResult.neededElsewhere);
      expect(g.tiles.where((t) => t.removed), isEmpty);
      expect(g.mistakes, 0);
      expect(g.timeLeftMs, 120000);
      expect(pair(g, 0, 2), TapResult.matched); // ប្រមូល
      expect(pair(g, 3, 1), TapResult.matched); // កាប់
      expect(g.status, GameStatus.won);
    });
  });

  group('combo', () {
    test('within 5 s the combo grows, after that it goes back to 1', () {
      final g = engineFor(column(['សា', 'លា', 'ភា', 'សា', 'ក', 'ាត់']));
      pair(g, 0, 1, 0); // 40
      pair(g, 2, 3, 3); // x2 = 80
      expect(g.combo, 2);
      expect(g.score, 120);
      expect(g.bestCombo, 2);
      // the board is cleared by the 3rd match, so check the points first
      g.tap(4, at(12));
      g.tap(5, at(12)); // 8 s later: x1 = 40
      expect(g.lastMatch!.combo, 1);
      expect(g.lastMatch!.points, 40);
    });

    test('a wrong pair resets the combo', () {
      final g = engineFor(column(['សា', 'លា', 'ភា', 'សា', 'ក', 'ាត់']));
      pair(g, 0, 1, 0);
      pair(g, 2, 4, 1); // ភា + ក: wrong
      pair(g, 2, 3, 2);
      expect(g.lastMatch!.combo, 1);
    });

    test('never more than x3', () {
      final g = engineFor(
        column(['សា', 'លា', 'ភា', 'សា', 'ក', 'ាត់', 'ប្រ', 'មូល', 'សា', 'លា']),
      );
      pair(g, 0, 1, 0);
      pair(g, 2, 3, 1);
      pair(g, 4, 5, 2);
      pair(g, 6, 7, 3);
      expect(g.combo, 3);
      expect(g.lastMatch!.points, 120);
    });
  });

  group('special tiles', () {
    test('gold doubles the points and counts as a gold match', () {
      final tiles = column(['សា', 'លា', 'ក', 'ាត់']);
      tiles[0].special = TileSpecial.gold;
      final g = engineFor(tiles);
      pair(g, 0, 1);
      expect(g.lastMatch!.points, 80);
      expect(g.goldMatches, 1);
    });

    test('clock adds 10 seconds', () {
      final tiles = column(['សា', 'លា', 'ក', 'ាត់']);
      tiles[1].special = TileSpecial.clock;
      final g = engineFor(tiles);
      g.tick(5000);
      pair(g, 0, 1);
      expect(g.timeLeftMs, 125000);
    });

    test('ice: frozen until 2 matches, then it can be picked', () {
      final tiles = column(['ក', 'ាត់', 'សា', 'លា', 'ភា', 'សា', 'ប្រ', 'មូល']);
      tiles[6].ice = iceMatches;
      tiles[7].ice = iceMatches;
      final g = engineFor(tiles);
      expect(g.tap(6, t0), TapResult.frozen);
      pair(g, 0, 1);
      expect(g.tiles[6].ice, 1);
      pair(g, 2, 3);
      expect(g.tiles[6].ice, 0);
      expect(pair(g, 6, 7), TapResult.matched);
    });

    test('if the only moves are under ice, all ice melts', () {
      final tiles = column(['ក', 'ាត់']);
      tiles[0].ice = 2;
      final g = engineFor(tiles);
      expect(g.tiles[0].ice, 0);
      expect(g.status, GameStatus.playing);
    });

    test('fog hides the writing on locked tiles only', () {
      final g = engineFor(part3Board(), fog: true);
      final s = g.snapshot();
      expect(s.tiles[b].hidden, isTrue); // locked
      expect(s.tiles[a].hidden, isFalse); // open
    });
  });

  group('end of a round', () {
    test(
      'Part 3 path 2 clears the board: won, time bonus, review question',
      () {
        final g = engineFor(part3Board(), missions: const [NoHintsMission()]);
        pair(g, a, f, 0);
        pair(g, b, e, 10);
        g.tick(20000);
        pair(g, c, d, 20);
        expect(g.status, GameStatus.won);
        expect(g.timeBonusPoints, 100 * timeBonusPerSecond);
        expect(g.score, 40 * 3 + 500);
        expect(g.stars, 2); // cleared + no hints
        final q = g.review!;
        expect(g.found.map((w) => w.word), contains(q.word.word));
        expect(q.options[q.correctIndex], q.word.meaning);
        expect(q.options.toSet().length, q.options.length);
      },
    );

    test('the review question gives +100 once', () {
      final g = engineFor(column(['ក', 'ាត់']));
      pair(g, 0, 1);
      final before = g.score;
      expect(g.answerReview(g.review!.correctIndex), isTrue);
      expect(g.score, before + reviewBonus);
      expect(g.answerReview(g.review!.correctIndex), isFalse);
      expect(g.score, before + reviewBonus);
    });

    test('daily adds +50', () {
      final g = engineFor(column(['ក', 'ាត់']), daily: true);
      pair(g, 0, 1);
      expect(g.dailyBonusPoints, dailyBonus);
    });

    test('Part 3 path 1 ends in No Moves Left', () {
      final g = engineFor(part3Board());
      expect(pair(g, e, f), TapResult.matched);
      expect(g.status, GameStatus.noMoves);
      expect(g.possibleMoves(), isEmpty);
      expect(g.tap(a, t0), TapResult.blocked);
    });

    test('shuffle on No Moves gives a board that can be played again', () {
      final g = engineFor(part3Board());
      pair(g, e, f);
      expect(g.shuffle(), isTrue);
      expect(g.shufflesLeft, 1);
      expect(g.status, GameStatus.playing);
      expect(g.possibleMoves(), isNotEmpty);
    });

    test('no shuffles left: shuffle does nothing', () {
      final g = engineFor(part3Board(), shuffles: 0);
      pair(g, e, f);
      expect(g.shuffle(), isFalse);
      expect(g.status, GameStatus.noMoves);
    });

    test('the clock reaching 0 is Time\'s Up', () {
      final g = engineFor(part3Board(), timeSec: 2);
      g.tap(a, t0);
      g.tick(1500);
      expect(g.status, GameStatus.playing);
      g.tick(600);
      expect(g.status, GameStatus.timeUp);
      expect(g.timeLeftMs, 0);
      expect(g.selectedId, isNull);
      expect(g.stars, 0);
    });

    test('a wrong pair can run the clock out', () {
      final g = engineFor(column(['សា', 'មូល', 'ប្រ', 'លា']), timeSec: 2);
      pair(g, 0, 1);
      expect(g.status, GameStatus.timeUp);
    });
  });

  group('hint, pause', () {
    test('hint lights up a real move and costs 20', () {
      final g = engineFor(part3Board());
      pair(g, a, f); // 40 points
      final move = g.hint()!;
      expect({move.a, move.b}, {b, e});
      expect(g.score, 20);
      expect(g.hintsLeft, 2);
      expect(g.hintsUsed, 1);
      expect(g.snapshot().tiles[b].hinted, isTrue);
    });

    test('hint never takes the score below 0', () {
      final g = engineFor(part3Board());
      g.hint();
      expect(g.score, 0);
    });

    test('the hint on the Part 3 board picks A + F, not the trap E + F', () {
      final g = engineFor(part3Board());
      // Both are listed: the writing check can't see the trap (Part 3).
      expect(g.possibleMoves().length, 2);
      final move = g.hint()!;
      expect({move.a, move.b}, {a, f});
    });

    test('no hints left: null', () {
      final g = engineFor(part3Board(), hints: 0);
      expect(g.hint(), isNull);
    });

    test('pause stops the clock and taps', () {
      final g = engineFor(part3Board());
      g.pause();
      g.tick(5000);
      expect(g.timeLeftMs, 120000);
      expect(g.tap(a, t0), TapResult.blocked);
      g.resume();
      g.tick(1000);
      expect(g.timeLeftMs, 119000);
    });
  });

  group('game factory', () {
    final all = Dictionary(bundledWords);

    test('every level can start with the sample words', () {
      for (final level in bundledLevels) {
        final g = startLevel(
          level,
          allWords: bundledWords,
          dictionary: all,
          rng: Rng(level.level),
        );
        expect(g.status, GameStatus.playing, reason: 'level ${level.level}');
        expect(g.possibleMoves(), isNotEmpty);
        expect(g.timeLimitMs, level.timeLimitSec * 1000);
        expect(
          g.tiles.where((t) => t.special == TileSpecial.gold).length,
          level.specials.gold,
        );
      }
    });

    test('the daily board is the same all day', () {
      final day = DateTime(2026, 12, 26);
      final g1 = startDaily(day, allWords: bundledWords, dictionary: all);
      final g2 = startDaily(
        day.add(const Duration(hours: 5)),
        allWords: bundledWords,
        dictionary: all,
      );
      expect(g1.tiles.map((t) => t.face), g2.tiles.map((t) => t.face));
      expect(g1.tiles.length, layoutsById[dailyLayout]!.slots.length);
      expect(g1.daily, isTrue);
    });

    test('quick play uses the learned words', () {
      final learned = bundledWords.take(3).toList();
      final g = startQuickPlay(
        learned: learned,
        allWords: bundledWords,
        dictionary: all,
        rng: Rng(1),
      );
      final pieces = {
        for (final w in learned) ...[w.part1, w.part2],
      };
      expect(g.tiles.every((t) => pieces.contains(t.face)), isTrue);
    });

    test('a whole level can be played to the end by following hints', () {
      for (final level in bundledLevels) {
        final g = startLevel(
          level,
          allWords: bundledWords,
          dictionary: all,
          rng: Rng(100 + level.level),
        )..shufflesLeft = 1000;
        var now = t0;
        while (g.status == GameStatus.playing) {
          final move = g.possibleMoves().first;
          now = now.add(const Duration(seconds: 1));
          g.tap(move.a, now);
          expect(g.tap(move.b, now), TapResult.matched);
          if (g.status == GameStatus.noMoves) expect(g.shuffle(), isTrue);
        }
        expect(g.status, GameStatus.won, reason: 'level ${level.level}');
      }
    });
  });

  group('board shape', () {
    // T1 sits on top of T0. Taking T2 + T3 (ភា + សា) first would leave
    // T0 + T1 stacked: the pieces make សាលា, but T0 could never open.
    List<Tile> stackedBoard() => [
      Tile(id: 0, slot: const Slot(0, 0, 0), face: 'សា'),
      Tile(id: 1, slot: const Slot(0, 0, 1), face: 'លា'),
      Tile(id: 2, slot: const Slot(4, 0, 0), face: 'ភា'),
      Tile(id: 3, slot: const Slot(8, 0, 0), face: 'សា'),
    ];

    test('a match that would leave 2 stacked tiles is refused', () {
      final g = engineFor(stackedBoard());
      g.tap(2, t0);
      expect(g.tap(3, t0), TapResult.neededElsewhere);
      expect(g.tiles.where((t) => t.removed), isEmpty);
    });

    test('hints only offer moves that keep the board finishable', () {
      final g = engineFor(stackedBoard());
      expect(g.possibleMoves().map((m) => {m.a, m.b}), [
        {1, 3},
      ]);
      g.tap(1, t0);
      expect(g.tap(3, t0), TapResult.matched);
      g.tap(0, t0);
      expect(g.tap(2, t0), TapResult.matched);
      expect(g.status, GameStatus.won);
    });
  });
}
