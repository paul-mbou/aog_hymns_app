import 'dart:async';

import 'package:aog_hymns_app/app/locale/locale_provider.dart';
import 'package:aog_hymns_app/app/lyric/lyric_controller.dart';
import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _favoriteIdsKey = 'favorite_lyric_ids';

bool _idEquals(dynamic a, dynamic b) =>
    a == b || a.toString().toLowerCase() == b.toString().toLowerCase();

String _idKey(dynamic id) => id.toString();

LanguageEnum _deviceLanguage(Ref ref) =>
    ref.read(deviceLocaleProvider) == LanguageEnum.en.name
    ? LanguageEnum.en
    : LanguageEnum.fr;

/// Language used to display the favorites list (toggled in the favorites screen).
final favoriteViewLanguageProvider =
    NotifierProvider<FavoriteViewLanguageNotifier, LanguageEnum>(
      FavoriteViewLanguageNotifier.new,
    );

class FavoriteViewLanguageNotifier extends Notifier<LanguageEnum> {
  @override
  LanguageEnum build() =>
      ref.watch(deviceLocaleProvider) == LanguageEnum.en.name
      ? LanguageEnum.en
      : LanguageEnum.fr;

  void toggle() {
    state = state == LanguageEnum.en ? LanguageEnum.fr : LanguageEnum.en;
  }

  void setLanguage(LanguageEnum lang) {
    state = lang;
  }
}

class FavoriteNotifier extends Notifier<List<Lyric>> {
  @override
  List<Lyric> build() {
    ref.watch(deviceLocaleProvider);
    ref.watch(favoriteViewLanguageProvider);
    _loadFromPrefs();
    return [];
  }

  Future<void> _loadFromPrefs() async {
    final storedKeys = await ref.read(favoriteIdsProvider.future);
    final viewLanguage = ref.read(favoriteViewLanguageProvider);
    final lyrics = viewLanguage == LanguageEnum.en
        ? ref.read(englishHymnProvider).value
        : ref.read(frenchHymnProvider).value;
    if (lyrics == null) return;
    final favoriteLyrics = lyrics
        .where((l) => storedKeys.contains(_idKey(l.id).toLowerCase()))
        .toList();
    state = favoriteLyrics;
  }

  /// Adds a lyric to favorites and persists its id with SharedPreferences.
  Future<void> _addFavorite(dynamic id) async {
    try {
      final lyrics = _deviceLanguage(ref) == LanguageEnum.en
          ? ref.read(englishHymnProvider).value
          : ref.read(frenchHymnProvider).value;
      final lyric = lyrics?.where((l) => _idEquals(l.id, id)).firstOrNull;
      if (lyric == null) throw Exception('Lyric not found');
      await ref.read(favoriteIdsProvider.notifier).add(_idKey(id));
      state = [...state, lyric];
    } catch (e) {
      debugPrint('Error adding favorite: ${e.toString()}');
    }
  }

  Future<void> _removeFavorite(dynamic id) async {
    try {
      await ref.read(favoriteIdsProvider.notifier).remove(_idKey(id));
      state = state.where((lyric) => !_idEquals(lyric.id, id)).toList();
    } catch (e) {
      debugPrint('Error removing favorite: ${e.toString()}');
    }
  }

  Future<void> toggleFavorite(dynamic id) async {
    try {
      final ids = await ref.read(favoriteIdsProvider.future);
      final isFavorite = ids.contains(_idKey(id).toLowerCase());
      isFavorite ? await _removeFavorite(id) : await _addFavorite(id);
    } catch (e) {
      debugPrint('Error toggling favorite: ${e.toString()}');
    }
  }
}

final favoriteNotifierProvider =
    NotifierProvider<FavoriteNotifier, List<Lyric>>(FavoriteNotifier.new);

/// Lower-cased favorite ids, read from prefs once and kept in memory.
final favoriteIdsProvider =
    AsyncNotifierProvider<FavoriteIdsNotifier, Set<String>>(
      FavoriteIdsNotifier.new,
    );

class FavoriteIdsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_favoriteIdsKey) ?? const <String>[];
    return stored.map((e) => e.toLowerCase()).toSet();
  }

  Future<void> _persist(Set<String> Function(Set<String>) change) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_favoriteIdsKey) ?? const <String>[];
    final next = change(stored.map((e) => e.toLowerCase()).toSet());
    await prefs.setStringList(_favoriteIdsKey, next.toList());
    state = AsyncData(next);
  }

  Future<void> add(String idKey) =>
      _persist((ids) => {...ids, idKey.toLowerCase()});

  Future<void> remove(String idKey) =>
      _persist((ids) => {...ids}..remove(idKey.toLowerCase()));
}

/// One row only rebuilds when its own favorite flag changes.
final isFavoriteProvider = Provider.autoDispose
    .family<AsyncValue<bool>, String>((ref, String idKey) {
      final key = idKey.toLowerCase();
      return ref.watch(
        favoriteIdsProvider.select(
          (ids) => ids.whenData((set) => set.contains(key)),
        ),
      );
    });
