// Khmer text helpers. See GAME_LOGIC.md Part 8, "Khmer text".

/// The dotted circle shown in front of pieces that can't stand alone.
/// It's only for display, never part of the real text.
const dottedCircle = '\u25CC'; // ◌

/// Characters that can sneak into Khmer text and break matching:
/// zero-width space / non-joiner / joiner, the byte order mark, and the
/// dotted circle (in case someone typed it into the data).
final _invisible = RegExp('[\u200B\u200C\u200D\uFEFF\u25CC]');

/// Cleans a piece or word before storing or comparing it:
/// removes invisible characters and the dotted circle, then trims.
///
/// Note: Dart has no built-in Unicode normalize(). The backend normalizes
/// words (NFC) when they are saved, and content tests check bundled words.
String clean(String text) => text.replaceAll(_invisible, '').trim();

/// True if [piece] starts with a dependent sign: a vowel sign or mark,
/// including COENG (U+17D2, the start of every subscript consonant).
///
/// Range U+17B6–U+17D3. These pieces can never start a word.
bool startsWithDependent(String piece) {
  if (piece.isEmpty) return false;
  final first = piece.runes.first;
  return first >= 0x17B6 && first <= 0x17D3;
}

/// What to draw on a tile: dependent pieces get ◌ in front.
///
/// display('ាប់') == '◌ាប់', display('ប្រ') == 'ប្រ'
String display(String piece) =>
    startsWithDependent(piece) ? '$dottedCircle$piece' : piece;
