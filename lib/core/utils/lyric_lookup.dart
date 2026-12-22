import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:aog_hymns_app/core/utils/hymn_number.dart';

/// Finds a hymn in [lyrics] by published number (`1`, `77a`).
Lyric? findLyricByHymnNumber(Iterable<Lyric> lyrics, String raw) {
  final wanted = HymnNumber.tryParse(raw);
  if (wanted == null) return null;
  for (final lyric in lyrics) {
    final got = HymnNumber.tryParse(lyric.songNumber);
    if (got == null) continue;
    if (got.numeric == wanted.numeric && got.suffix == wanted.suffix) {
      return lyric;
    }
  }
  return null;
}
