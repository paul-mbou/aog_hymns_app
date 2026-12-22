/// Helpers for hymnal numbers that may include a letter suffix (`41a`, `160B`).
abstract final class HymnNumber {
  static final RegExp _pattern = RegExp(r'^(\d+)([a-zA-Z]*)$');

  /// Parses [raw] into a numeric part and optional letter suffix.
  ///
  /// Returns `null` when [raw] is empty or not a hymn-style number.
  static ({int numeric, String suffix})? tryParse(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final numeric = int.tryParse(match.group(1)!);
    if (numeric == null) return null;
    return (numeric: numeric, suffix: match.group(2)!.toLowerCase());
  }

  /// Numeric portion only (`41a` → `41`). Returns `0` when unparsable.
  static int numericPart(String raw) => tryParse(raw)?.numeric ?? 0;

  /// File-safe key for cache paths (`41a`, `160B` → `41a` / `160b`).
  static String fileKey(String raw) {
    final text = raw.trim().toLowerCase();
    if (text.isEmpty) return '0';
    final safe = text.replaceAll(RegExp(r'[^a-z0-9]'), '');
    return safe.isEmpty ? '0' : safe;
  }

  /// Sort order: `41` < `41a` < `41b` < `42`. Empty / invalid last.
  static int compare(String a, String b) {
    final pa = tryParse(a);
    final pb = tryParse(b);
    if (pa == null && pb == null) return 0;
    if (pa == null) return 1;
    if (pb == null) return -1;
    final byNum = pa.numeric.compareTo(pb.numeric);
    if (byNum != 0) return byNum;
    return pa.suffix.compareTo(pb.suffix);
  }
}
