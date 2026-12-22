import 'dart:convert';

import 'package:aog_hymns_app/core/utils/hymn_number.dart';

/// Payload convention for local + FCM taps.
///
/// - missing / empty → open the hymn list
/// - a hymn number (`1`, `77a`) → open that lyric detail
abstract final class NotificationPayload {
  static const String hymnKey = 'hymn';
  static const String hymnNumberKey = 'hymnNumber';

  static String encode(String? hymnNumber) {
    final hymn = parseHymnNumber(hymnNumber);
    if (hymn == null) return '';
    return jsonEncode({hymnKey: hymn});
  }

  static String? parseHymnNumber(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (text.isEmpty) return null;

    if (text.startsWith('{')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map) {
          return parseHymnNumber(
            decoded[hymnNumberKey]?.toString() ?? decoded[hymnKey]?.toString(),
          );
        }
      } catch (_) {
        return null;
      }
    }

    final parsed = HymnNumber.tryParse(text);
    if (parsed == null) return null;
    return '${parsed.numeric}${parsed.suffix}';
  }

  static String? fromData(Map<String, dynamic> data) {
    return parseHymnNumber(
      data[hymnNumberKey]?.toString() ?? data[hymnKey]?.toString(),
    );
  }
}
