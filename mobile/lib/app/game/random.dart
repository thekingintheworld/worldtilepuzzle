// Seeded random numbers. See GAME_LOGIC.md Part 9.4.
//
// We don't use dart:math Random(seed) because its sequence isn't promised
// to stay the same between Dart versions. With our own generator, the same
// seed always gives the same board on every phone and every app version:
// that's how the Daily Challenge gives everyone the same board, and how we
// can rebuild a board from a bug report.

const _mask32 = 0xFFFFFFFF;

/// 32-bit multiply, like JavaScript's Math.imul (low 32 bits kept).
int _imul(int a, int b) => (a * b) & _mask32;

/// mulberry32: a small, fast seeded random generator.
/// Gives the same numbers as the common JavaScript version.
class Rng {
  int _state;

  Rng(int seed) : _state = seed & _mask32;

  /// Next number from 0 to 2^32 − 1.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask32;
    var t = _state;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & _mask32;
    return (t ^ (t >>> 14)) & _mask32;
  }

  /// Next number from 0.0 (included) to 1.0 (not included).
  double nextDouble() => nextUint32() / 4294967296;

  /// Next whole number from 0 to [max] − 1.
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be > 0');
    return (nextDouble() * max).floor();
  }

  /// One random item from a non-empty list.
  T pick<T>(List<T> items) => items[nextInt(items.length)];

  /// A shuffled copy (Fisher–Yates). The original list is not changed.
  List<T> shuffled<T>(Iterable<T> items) {
    final list = [...items];
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }
}

/// Seed for the Daily Challenge: the date as a number, 19 Dec 2026 → 20261219.
/// Everyone who plays on the same date gets the same board.
/// Pass the date in Cambodia time so the board changes at midnight there.
int dailySeed(DateTime date) => date.year * 10000 + date.month * 100 + date.day;
