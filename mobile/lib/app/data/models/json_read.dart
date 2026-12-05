/// Tolerant JSON readers: Supabase returns numerics as int, double or string.
class JsonRead {
  JsonRead._();

  static String str(dynamic v, [String fallback = '']) => v == null ? fallback : v.toString();
  static String? strOrNull(dynamic v) => (v == null || v.toString().isEmpty) ? null : v.toString();

  static double number(dynamic v, [double fallback = 0]) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static int integer(dynamic v, [int fallback = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static bool boolean(dynamic v, [bool fallback = false]) => v is bool ? v : fallback;

  static DateTime? date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

  static List<String> strings(dynamic v) => v is List ? v.where((e) => e != null).map((e) => e.toString()).toList() : const [];

  static Map<String, dynamic> map(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : const {};
}
