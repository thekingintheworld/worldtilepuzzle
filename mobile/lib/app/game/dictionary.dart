// Which pieces make a word. See GAME_LOGIC.md Part 9.2 and 9.3.

import 'khmer.dart';
import 'models.dart';

/// A pair of pieces that make a word, for example ('ប្រ', 'មូល').
typedef PiecePair = (String, String);

class Dictionary {
  final Map<String, WordEntry> _byWord = {};
  final Map<String, List<PiecePair>?> _pairCache = {};

  /// Builds the dictionary once from the word list.
  /// If the same word appears twice, the first one is kept.
  Dictionary(Iterable<WordEntry> words) {
    for (final w in words) {
      _byWord.putIfAbsent(clean(w.word), () => w);
    }
  }

  int get length => _byWord.length;

  /// The word made by pieces [a] and [b], in either tap order, or null.
  ///
  /// findWord('ប្រ', 'មូល') and findWord('មូល', 'ប្រ') both give ប្រមូល.
  WordEntry? findWord(String a, String b) => _lookup(a, b) ?? _lookup(b, a);

  WordEntry? _lookup(String first, String second) {
    final f = clean(first);
    if (startsWithDependent(f)) return null; // ◌ាប់ can't start a word
    return _byWord[f + clean(second)];
  }

  /// Can these pieces all be split into dictionary words?
  ///
  /// Returns the pairs if yes (shuffle needs them), or null if no.
  /// Positions on the board are ignored: this only looks at the writing.
  /// Used for the "needed elsewhere" card and to make sure a board can
  /// still be finished.
  List<PiecePair>? pairUp(List<String> pieces) {
    if (pieces.isEmpty) return [];
    if (pieces.length.isOdd) return null;

    final sorted = [...pieces]..sort();
    final key = sorted.join('|');
    if (_pairCache.containsKey(key)) return _pairCache[key];

    final first = sorted.first;
    final rest = sorted.sublist(1);
    List<PiecePair>? result;
    final tried = <String>{}; // same piece twice gives the same answer
    for (var i = 0; i < rest.length && result == null; i++) {
      if (!tried.add(rest[i])) continue;
      if (findWord(first, rest[i]) == null) continue;
      final sub = pairUp([...rest.sublist(0, i), ...rest.sublist(i + 1)]);
      if (sub != null) result = [(first, rest[i]), ...sub];
    }

    _pairCache[key] = result;
    return result;
  }

  bool canAllBePaired(List<String> pieces) => pairUp(pieces) != null;
}

/// Checks a word list and returns a list of problems (empty = all good).
///
/// Used by content tests, and it's the same check the admin web does in
/// the Add / Edit word form:
/// - part1 + part2 must equal the word
/// - part1 can't start with a dependent sign (◌ាប់ can't start a word)
/// - no empty fields, no duplicate ids or words, tier is 1–3
List<String> validateWords(Iterable<WordEntry> words) {
  final problems = <String>[];
  final ids = <String>{};
  final seenWords = <String>{};

  for (final w in words) {
    final word = clean(w.word);
    final p1 = clean(w.part1);
    final p2 = clean(w.part2);

    if (word.isEmpty || p1.isEmpty || p2.isEmpty) {
      problems.add('${w.id}: word or a piece is empty');
      continue;
    }
    if (p1 + p2 != word) {
      problems.add('${w.id}: "$p1" + "$p2" does not make "$word"');
    }
    if (startsWithDependent(p1)) {
      problems.add('${w.id}: part1 "$p1" starts with a dependent sign');
    }
    if (w.tier < 1 || w.tier > 3) {
      problems.add('${w.id}: tier must be 1, 2 or 3');
    }
    if (!ids.add(w.id)) problems.add('${w.id}: duplicate id');
    if (!seenWords.add(word)) problems.add('${w.id}: duplicate word "$word"');
  }
  return problems;
}
