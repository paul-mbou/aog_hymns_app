import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages the local AG Hymns cache synced from Firestore (`ag_songs`).
///
/// The cache file is versioned. Increment [_cacheVersion] whenever the
/// [HarmonyForgeContent] model gains new fields so stale caches are
/// automatically invalidated instead of silently serving incomplete data.
class HarmonyForgeSyncService {
  HarmonyForgeSyncService({this.fileNamePrefix = 'ag_hymns'});

  final String fileNamePrefix;

  static const String _exportFileName = 'ag_hymns_export.json';

  /// Bump this whenever fields are added/removed from [HarmonyForgeContent].
  static const int _cacheVersion = 3;

  static const String _header = '{"version":$_cacheVersion,';

  Future<File> _cacheFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File(p.join(directory.path, _exportFileName));
  }

  /// True when a version-matching catalog file exists on disk.
  Future<bool> hasLocalCatalog() async {
    final file = await _cacheFile();
    if (!await file.exists()) return false;
    try {
      final head = await file
          .openRead(0, _header.length)
          .transform(utf8.decoder)
          .join();
      return head == _header && await file.length() > _header.length + 12;
    } catch (_) {
      return false;
    }
  }

  /// Reads the cached hymn list on a background isolate.
  Future<List<dynamic>?> readLocalExport() async {
    final file = await _cacheFile();
    if (!await file.exists()) return null;
    final path = file.path;
    try {
      final result = await Isolate.run(() => _decode(path));
      if (result == _stale) {
        await file.delete();
        return null;
      }
      return result as List<dynamic>?;
    } catch (_) {
      return null;
    }
  }

  static const _stale = 'stale';

  static Object? _decode(String path) {
    final raw = jsonDecode(File(path).readAsStringSync());
    if (raw is! Map<String, dynamic>) return null;
    if (raw['version'] != _cacheVersion) return _stale;
    final data = raw['data'];
    return data is List ? data : null;
  }

  /// Saves [items] to the local cache atomically on a background isolate.
  Future<void> saveToLocalAsArray(List<dynamic> items) async {
    final file = await _cacheFile();
    final path = file.path;
    await Isolate.run(() {
      final payload = <String, dynamic>{
        'version': _cacheVersion,
        'data': items,
      };
      final tmp = File('$path.tmp')
        ..writeAsStringSync(jsonEncode(payload), flush: true);
      tmp.renameSync(path);
    });
  }

  /// Deletes the local cache file, forcing a fresh load on the next launch.
  Future<void> clearCache() async {
    final file = await _cacheFile();
    if (await file.exists()) await file.delete();
  }
}
