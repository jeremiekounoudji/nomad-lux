import 'package:intl/intl.dart';

/// Money, dates and counts, formatted once for the whole app.
class Formatters {
  Formatters._();

  static const _zeroDecimal = {'XOF', 'XAF', 'RWF', 'UGX', 'JPY'};

  static int decimalsFor(String currency) => _zeroDecimal.contains(currency.toUpperCase()) ? 0 : 2;

  /// 63184.67 XOF -> "63 185 XOF"; 380 USD -> "$380".
  static String money(num amount, String currency) {
    final c = currency.toUpperCase();
    final decimals = decimalsFor(c);
    if (c == 'USD') return NumberFormat.currency(locale: 'en_US', symbol: r'$', decimalDigits: decimals).format(amount);
    if (c == 'EUR') return NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: decimals).format(amount);
    final n = NumberFormat.decimalPattern('fr_FR')..minimumFractionDigits = decimals..maximumFractionDigits = decimals;
    return '${n.format(amount)} $c';
  }

  /// Instagram-style compact counts: 950, 1.2K, 3.4M.
  static String compact(num value) {
    if (value < 1000) return value.toInt().toString();
    return NumberFormat.compact(locale: 'en_US').format(value);
  }

  /// "2 nights", "1 night".
  static String nights(int n) => '$n ${n == 1 ? 'night' : 'nights'}';

  static String shortDate(DateTime d) => DateFormat('d MMM').format(d);
  static String fullDate(DateTime d) => DateFormat('d MMM y').format(d);
  static String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static String dateRange(DateTime a, DateTime b) =>
      a.year == b.year ? '${shortDate(a)} – ${fullDate(b)}' : '${fullDate(a)} – ${fullDate(b)}';

  /// Instagram relative time: "now", "5m", "3h", "2d", "4w", then a date.
  static String relative(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    if (diff.inDays < 56) return '${diff.inDays ~/ 7}w';
    return shortDate(time);
  }

  /// "smart_home" -> "Smart home".
  static String humanize(String raw) {
    final s = raw.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }
}
