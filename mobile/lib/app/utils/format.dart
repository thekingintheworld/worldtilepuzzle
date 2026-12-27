/// 1120 → "1,120"
String formatNumber(int n) {
  final digits = n.abs().toString();
  final out = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// "December 16, 2026"
String formatLongDate(DateTime d) =>
    '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// "1 time", "3 times"
String plural(int n, String one, [String? many]) =>
    '$n ${n == 1 ? one : (many ?? '${one}s')}';

/// Clock text: 135000 ms → "02:15". Rounds up, so "00:00" means time's up.
String formatClock(int ms) {
  final total = ms <= 0 ? 0 : (ms + 999) ~/ 1000;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(total ~/ 60)}:${two(total % 60)}';
}
