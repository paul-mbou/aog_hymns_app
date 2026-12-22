import 'package:aog_hymns_app/core/models/harmony_forge_hymn.dart';
import 'package:aog_hymns_app/core/utils/hymn_number.dart';
import 'package:flutter/foundation.dart';

/// UI model for a single hymn in one language (used in list and detail screens).
class Lyric {
  const Lyric({
    this.songTitle = '',
    this.songNumber = '',
    this.songId = 0,
    required this.id,
    this.chorus = '',
    this.key = '',
    this.author = '',
    this.year = '',
    this.enLyrics = const [],
    this.history = '',
    this.audioUrl = '',
    this.partitionUrl = '',
    this.contentLanguage = 'en',
    this.availableInEn = false,
    this.availableInFr = false,
  });

  final dynamic id;
  final String songTitle;

  /// Hymn number as published (`41`, `41a`, `160B`). Prefer this over [songId].
  final String songNumber;

  /// Numeric portion of [songNumber] (`41a` → `41`). Kept for sorting helpers.
  final int songId;
  final String chorus;
  final String key;
  final String author;

  /// Composition year from the JSON `year` field (e.g. "1890" or "1851-1936").
  final String year;

  final List<String> enLyrics;

  /// Story behind the hymn (plain text or HTML). Empty when unpublished.
  final String history;

  final String audioUrl;
  final String partitionUrl;

  /// Locale key for this list row (`en` or `fr`). Used for per-language media
  /// cache file names.
  final String contentLanguage;

  /// True when [HarmonyForgeHymn.content] has meaningful English text.
  final bool availableInEn;

  /// True when [HarmonyForgeHymn.content] has meaningful French text.
  final bool availableInFr;

  /// Whether [content] is complete enough to show in a language list.
  ///
  /// Requires a real title, or a hymn number plus at least one verse — never
  /// blank "Untitled" stubs that only have leftover empty fields.
  static bool hasMeaningfulContent(HarmonyForgeContent? content) {
    if (content == null) return false;
    if (content.title.trim().isNotEmpty) return true;
    final hasNumber = content.number.trim().isNotEmpty;
    final hasVerse = content.verses.any((line) => line.trim().isNotEmpty);
    return hasNumber && hasVerse;
  }

  /// Builds a [Lyric] from a HarmonyForge hymn and language.
  ///
  /// Title, verses, chorus, and metadata come from the **primary** language
  /// only (no silent cross-language text fallback). Audio / partition URLs may
  /// still fall back to the other language when the primary omits them.
  static Lyric fromHarmonyForge(HarmonyForgeHymn hymn, bool useFrench) {
    final primaryLang = useFrench ? 'fr' : 'en';
    final fallbackLang = useFrench ? 'en' : 'fr';
    final primary = hymn.content[primaryLang];
    final fallback = hymn.content[fallbackLang];
    final hasEn = hasMeaningfulContent(hymn.content['en']);
    final hasFr = hasMeaningfulContent(hymn.content['fr']);

    if (primary == null) {
      return Lyric(
        id: hymn.id,
        contentLanguage: primaryLang,
        availableInEn: hasEn,
        availableInFr: hasFr,
      );
    }

    final number = primary.number.trim();
    // Catalog exports sometimes leave trailing commas / spaces on titles.
    final title = primary.title.trim().replaceAll(RegExp(r'[,\s]+$'), '');
    final authorRaw = primary.author.trim();
    final yearRaw = primary.year.trim();
    // Prefer the dedicated year field; otherwise recover it from author text
    // before stripping parenthetical years for display.
    final year = yearRaw.isNotEmpty
        ? yearRaw
        : (RegExp(r'\b([12][0-9]{3})\b').firstMatch(authorRaw)?.group(1) ??
            '');
    final author = cleanAuthorForDisplay(authorRaw);
    final key = primary.key.trim();
    final chorus = primary.chorus.trim();
    final verses = primary.verses;
    final history = primary.history.trim();
    final audio = _firstNonEmpty(primary.audioUrl, fallback?.audioUrl);
    final partition = _firstNonEmpty(
      primary.partitionUrl,
      fallback?.partitionUrl,
    );
    final parsedSongId = HymnNumber.numericPart(number);
    // Prefer a real title; numbered hymns without a title stay "Hymn N".
    // Never invent a bare "Untitled" label — those rows are filtered out.
    final resolvedTitle = title.isNotEmpty
        ? title
        : (number.isNotEmpty ? 'Hymn $number' : '');

    return Lyric(
      id: hymn.id,
      songTitle: resolvedTitle,
      songNumber: number,
      songId: parsedSongId,
      chorus: chorus,
      key: key,
      author: author,
      year: year,
      enLyrics: verses,
      history: history,
      audioUrl: audio,
      partitionUrl: partition,
      contentLanguage: primaryLang,
      availableInEn: hasEn,
      availableInFr: hasFr,
    );
  }

  Lyric copyWith({
    String? songTitle,
    String? songNumber,
    int? songId,
    dynamic id,
    String? chorus,
    String? key,
    String? author,
    String? year,
    List<String>? enLyrics,
    String? history,
    String? audioUrl,
    String? partitionUrl,
    String? contentLanguage,
    bool? availableInEn,
    bool? availableInFr,
  }) {
    return Lyric(
      songTitle: songTitle ?? this.songTitle,
      songNumber: songNumber ?? this.songNumber,
      songId: songId ?? this.songId,
      id: id ?? this.id,
      chorus: chorus ?? this.chorus,
      key: key ?? this.key,
      author: author ?? this.author,
      year: year ?? this.year,
      enLyrics: enLyrics ?? this.enLyrics,
      history: history ?? this.history,
      audioUrl: audioUrl ?? this.audioUrl,
      partitionUrl: partitionUrl ?? this.partitionUrl,
      contentLanguage: contentLanguage ?? this.contentLanguage,
      availableInEn: availableInEn ?? this.availableInEn,
      availableInFr: availableInFr ?? this.availableInFr,
    );
  }

  @override
  String toString() {
    return 'Lyric(songTitle: $songTitle, songNumber: $songNumber, '
        'songId: $songId, id: $id, ...)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lyric &&
        other.songTitle == songTitle &&
        other.songNumber == songNumber &&
        other.songId == songId &&
        other.id == id &&
        other.chorus == chorus &&
        other.key == key &&
        other.author == author &&
        other.year == year &&
        listEquals(other.enLyrics, enLyrics) &&
        other.history == history &&
        other.contentLanguage == contentLanguage &&
        other.availableInEn == availableInEn &&
        other.availableInFr == availableInFr;
  }

  @override
  int get hashCode {
    return songTitle.hashCode ^
        songNumber.hashCode ^
        songId.hashCode ^
        id.hashCode ^
        chorus.hashCode ^
        key.hashCode ^
        author.hashCode ^
        year.hashCode ^
        enLyrics.hashCode ^
        history.hashCode ^
        contentLanguage.hashCode ^
        availableInEn.hashCode ^
        availableInFr.hashCode;
  }

  /// Composition year for display.
  ///
  /// Returns the dedicated [year] field when populated; otherwise extracts the
  /// first 4-digit year found in [author] (e.g. "Russell Kelso Carter (1891)"
  /// → "1891"). Returns an empty string when no year can be determined.
  String get displayYear {
    if (year.isNotEmpty) return year;
    final match = RegExp(r'\b([12][0-9]{3})\b').firstMatch(author);
    return match?.group(1) ?? '';
  }

  /// Human-friendly number shown in UI (`41`, `41a`, …).
  String get displayNumber => songNumber.trim();

  /// Whether this hymn has a counterpart in the other language.
  bool get hasOtherLanguage {
    if (contentLanguage == 'fr') return availableInEn;
    return availableInFr;
  }

  /// Whether [history] has readable content (ignores empty HTML shells).
  bool get hasHistory {
    final plain = history
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
    return plain.isNotEmpty;
  }

  /// Normalizes catalog author strings for UI (list + detail).
  ///
  /// Catalog exports often embed the year in parentheses and leave trailing
  /// commas or stray "in" before the year — e.g.
  /// `Augustus M. Toplady, (1891)` or `Elisha A. Hoffman in (1878)`.
  /// The year is shown separately via [displayYear], so strip it here.
  static String cleanAuthorForDisplay(String raw) {
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;

    // Drop parentheticals that contain a 4-digit year (incl. ranges).
    cleaned = cleaned.replaceAll(
      RegExp(r'\s*\([^)]*\b[12][0-9]{3}\b[^)]*\)'),
      '',
    );
    // OCR/export leftover: "Hoffman in" after the year paren is removed.
    cleaned = cleaned.replaceAll(RegExp(r'\s+in\s*$', caseSensitive: false), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s*,\s*,+'), ',');
    cleaned = cleaned.replaceAll(RegExp(r'\s{2,}'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'[,\s]+$'), '');
    cleaned = cleaned.replaceAll(RegExp(r'^[,\s]+'), '');
    return cleaned.trim();
  }

  static String _firstNonEmpty(String? first, String? second) {
    final firstValue = first?.trim() ?? '';
    if (firstValue.isNotEmpty) return firstValue;
    return second?.trim() ?? '';
  }
}
