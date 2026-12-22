import 'dart:async';
import 'dart:convert';

import 'package:aog_hymns_app/app/harmonyforge/harmonyforge_sync_service.dart';
import 'package:aog_hymns_app/core/models/harmony_forge_hymn.dart';
import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:aog_hymns_app/core/utils/hymn_number.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bundled fallback catalog shipped with the app for offline first launch.
const String kBundledHymnsAsset = 'assets/ag_hymns.json';

/// Firestore collection name for AG Hymns (matches ag-hymns-dashboard).
const String kSongsCollectionId = 'ag_songs';

/// Thrown when hymns cannot be loaded from any source.
class LyricsUnavailableException implements Exception {
  const LyricsUnavailableException(this.message);
  final String message;

  @override
  String toString() => 'LyricsUnavailableException: $message';
}

/// Loads lyrics cache-first from Firestore (`ag_songs`), with silent
/// background refresh and fallback to the bundled `assets/ag_hymns.json`.
class LyricRepository {
  LyricRepository({
    HarmonyForgeSyncService? harmonyForgeSync,
    FirebaseFirestore? firestore,
  }) : _cache = harmonyForgeSync ?? HarmonyForgeSyncService(),
       _firestoreOverride = firestore;

  final HarmonyForgeSyncService _cache;
  final FirebaseFirestore? _firestoreOverride;

  static const Duration _firestoreTimeout = Duration(seconds: 10);

  List<Lyric>? _cachedEn;
  List<Lyric>? _cachedFr;
  Future<List<HarmonyForgeHymn>>? _serverFetch;
  Future<void>? _loadInFlight;
  bool _silentRefreshStarted = false;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  /// True when either the synced disk cache or the bundled asset is readable.
  Future<bool> hasLocalCatalog() async {
    if (await _cache.hasLocalCatalog()) return true;
    try {
      await rootBundle.load(kBundledHymnsAsset);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetches all hymns from Firestore (`ag_songs`) directly from the server.
  Future<List<HarmonyForgeHymn>> fetchFromFirestore() async {
    final snapshot = await _firestore
        .collection(kSongsCollectionId)
        .get(const GetOptions(source: Source.server))
        .timeout(_firestoreTimeout);
    return snapshot.docs.map((doc) {
      final data = doc.data();
      final map = Map<String, dynamic>.from(data);
      if (!map.containsKey('id')) map['id'] = doc.id;
      return HarmonyForgeHymn.fromJson(map);
    }).toList();
  }

  /// Forces a server fetch from Firestore and updates the local disk cache.
  ///
  /// Throws if Firestore is unreachable so pull-to-refresh can report the
  /// error while preserving already-loaded hymns.
  Future<void> refreshCatalog() async {
    final hymns = await _fetchAndCache();
    _applyHymns(hymns);
  }

  Future<List<Lyric>> loadEnglishLyrics() async {
    await _ensureCatalog();
    return _cachedEn!;
  }

  Future<List<Lyric>> loadFrenchLyrics() async {
    await _ensureCatalog();
    return _cachedFr!;
  }

  Future<void> _ensureCatalog() {
    if (_cachedEn != null && _cachedFr != null) {
      return Future.value();
    }
    return _loadInFlight ??= () async {
      try {
        // 1. Try synced local disk cache first (instant startup).
        final cached = await _readCachedHymns();
        if (cached != null && cached.isNotEmpty) {
          _applyHymns(cached);
          _refreshCacheSilently();
          return;
        }

        // 2. Try fresh fetch from Firestore (`ag_songs`).
        try {
          final remote = await _fetchAndCache();
          _applyHymns(remote);
          return;
        } catch (e) {
          debugPrint('Firestore fetch failed, falling back to asset: $e');
        }

        // 3. Offline fallback: bundled `assets/ag_hymns.json`.
        final raw = await rootBundle.loadString(kBundledHymnsAsset);
        final catalog = await compute(_decodeCatalog, raw);
        if (catalog.en.isEmpty && catalog.fr.isEmpty) {
          throw const LyricsUnavailableException(
            'Bundled hymn catalog is empty.',
          );
        }
        _cachedEn = catalog.en;
        _cachedFr = catalog.fr;
      } catch (e) {
        if (e is LyricsUnavailableException) rethrow;
        throw LyricsUnavailableException(
          'Failed to load hymn catalog: $e',
        );
      } finally {
        _loadInFlight = null;
      }
    }();
  }

  Future<List<HarmonyForgeHymn>> _fetchAndCache() {
    return _serverFetch ??= () async {
      try {
        final hymns = await fetchFromFirestore();
        if (hymns.isEmpty) {
          throw const LyricsUnavailableException(
            'Firestore returned no hymns.',
          );
        }
        await _saveToCacheHymns(hymns);
        return hymns;
      } finally {
        _serverFetch = null;
      }
    }();
  }

  void _refreshCacheSilently() {
    if (_silentRefreshStarted) return;
    _silentRefreshStarted = true;
    unawaited(
      _fetchAndCache().then(_applyHymns, onError: (Object _) {}),
    );
  }

  void _applyHymns(List<HarmonyForgeHymn> hymns) {
    _cachedEn = _project(hymns, french: false);
    _cachedFr = _project(hymns, french: true);
  }

  Future<void> _saveToCacheHymns(List<HarmonyForgeHymn> hymns) async {
    try {
      final list = hymns.map((h) => h.toJson()).toList();
      await _cache.saveToLocalAsArray(list);
    } catch (_) {}
  }

  Future<List<HarmonyForgeHymn>?> _readCachedHymns() async {
    final raw = await _cache.readLocalExport();
    if (raw == null) return null;
    try {
      return raw
          .map(
            (e) =>
                HarmonyForgeHymn.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (_) {
      return null;
    }
  }

  static _DecodedCatalog _decodeCatalog(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw StateError('Bundled hymn catalog is not a JSON array.');
    }
    final hymns = decoded
        .map(
          (e) =>
              HarmonyForgeHymn.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
    return _DecodedCatalog(
      en: _project(hymns, french: false),
      fr: _project(hymns, french: true),
    );
  }

  static List<Lyric> _project(
    List<HarmonyForgeHymn> hymns, {
    required bool french,
  }) {
    final projected = hymns
        .map((h) => Lyric.fromHarmonyForge(h, french))
        .where((l) => french ? l.availableInFr : l.availableInEn)
        .where((l) {
          final title = l.songTitle.trim();
          if (title.isEmpty) return false;
          return title.toLowerCase() != 'untitled';
        })
        .toList();
    projected.sort(
      (a, b) => HymnNumber.compare(a.songNumber, b.songNumber),
    );
    return projected;
  }
}

class _DecodedCatalog {
  const _DecodedCatalog({required this.en, required this.fr});

  final List<Lyric> en;
  final List<Lyric> fr;
}

final harmonyForgeSyncServiceProvider = Provider<HarmonyForgeSyncService>(
  (ref) => HarmonyForgeSyncService(),
);

final lyricRepositoryProvider = Provider<LyricRepository>(
  (ref) => LyricRepository(
    harmonyForgeSync: ref.watch(harmonyForgeSyncServiceProvider),
  ),
);
