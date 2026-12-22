import 'dart:async';
import 'dart:io';

import 'package:aog_hymns_app/core/utils/hymn_number.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Describes why a media download failed.
enum MediaDownloadFailure {
  /// The hymn has no URL configured for this media type.
  noUrl,

  /// The URL string is malformed and cannot be parsed.
  invalidUrl,

  /// The device has no internet connection.
  noInternet,

  /// The server refused access (HTTP 401 or 403).
  forbidden,

  /// The remote file was not found (HTTP 404).
  notFound,

  /// The server returned an unexpected non-200 response.
  serverError,
}

/// Thrown by [HarmonyForgeMediaService] when a download cannot proceed.
class MediaDownloadException implements Exception {
  /// Creates a [MediaDownloadException] with the given [failure] reason.
  const MediaDownloadException(this.failure, {this.statusCode});

  /// Why the download failed.
  final MediaDownloadFailure failure;

  /// HTTP status code when [failure] is [MediaDownloadFailure.serverError].
  final int? statusCode;

  @override
  String toString() =>
      'MediaDownloadException(${failure.name}, '
      'statusCode: $statusCode)';
}

/// Downloads hymn audio and partition files from direct URLs.
///
/// Files are stored in the app's documents directory, keyed by hymn number
/// and [contentLanguage] (e.g. `en` / `fr`) so each locale can cache different
/// assets:
/// - Audio:
///   `{appDocumentsDir}/songs/song_{songNumber}_{contentLanguage}.mp3`
/// - Partition:
///   `{appDocumentsDir}/partitions/partition_{songNumber}_{contentLanguage}.{ext}`
///   where `{ext}` is inferred from the remote URL (pdf, png, jpg, jpeg, webp).
class HarmonyForgeMediaService {
  HarmonyForgeMediaService({
    this.audioSubdir = 'songs',
    this.partitionSubdir = 'partitions',
    this.audioExtension = 'mp3',
  });

  final String audioSubdir;
  final String partitionSubdir;
  final String audioExtension;

  /// All partition file extensions the service recognises.
  static const List<String> supportedPartitionExtensions = [
    'pdf',
    'png',
    'jpg',
    'jpeg',
    'webp',
  ];

  /// Extracts the file extension from [url], defaulting to `pdf`.
  static String partitionExtensionFromUrl(String url) {
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    return supportedPartitionExtensions.firstWhere(
      (ext) => path.endsWith('.$ext'),
      orElse: () => 'pdf',
    );
  }

  static String _normalizedLanguage(String contentLanguage) {
    final raw = contentLanguage.trim().toLowerCase();
    if (raw.isEmpty) return 'en';
    final safe = raw.replaceAll(RegExp(r'[^a-z0-9_-]'), '');
    return safe.isEmpty ? 'en' : safe;
  }

  static String _songKey(String songNumber) => HymnNumber.fileKey(songNumber);

  /// Returns the local file path if a valid (non-empty) audio file for
  /// [songNumber] is cached, else null.
  ///
  /// A zero-byte file — left by a previously interrupted download — is
  /// treated as absent and deleted automatically.
  Future<String?> getLocalAudioPath(
    String songNumber,
    String contentLanguage,
  ) async {
    final dir = await _getSongsDirectory();
    final key = _songKey(songNumber);
    final file = File(_audioFilePath(dir.path, key, contentLanguage));
    final path = await _validPathOrNull(file);
    if (path != null) return path;
    // Legacy int-only / unkeyed paths from older builds.
    final legacyLang = File(
      _audioFilePath(dir.path, songNumber.trim(), contentLanguage),
    );
    final legacyLangPath = await _validPathOrNull(legacyLang);
    if (legacyLangPath != null) return legacyLangPath;
    final legacy = File('${dir.path}/song_$key.$audioExtension');
    return _validPathOrNull(legacy);
  }

  /// Returns the local file path if a valid (non-empty) partition for
  /// [songNumber] is cached in any supported format, else null.
  ///
  /// Checks every extension in [supportedPartitionExtensions] so that files
  /// downloaded as PDF, PNG, JPG, or WEBP are all discovered.
  /// A zero-byte file is treated as absent and deleted automatically.
  Future<String?> getLocalPartitionPath(
    String songNumber,
    String contentLanguage,
  ) async {
    final dir = await _getPartitionsDirectory();
    final lang = _normalizedLanguage(contentLanguage);
    final key = _songKey(songNumber);
    for (final ext in supportedPartitionExtensions) {
      final file = File('${dir.path}/partition_${key}_$lang.$ext');
      final valid = await _validPathOrNull(file);
      if (valid != null) return valid;
    }
    for (final ext in supportedPartitionExtensions) {
      final legacy = File('${dir.path}/partition_$key.$ext');
      final valid = await _validPathOrNull(legacy);
      if (valid != null) return valid;
    }
    return null;
  }

  /// Returns [file.path] when the file exists and has content; otherwise
  /// deletes any leftover empty file and returns null.
  Future<String?> _validPathOrNull(File file) async {
    if (!file.existsSync()) return null;
    if (file.lengthSync() == 0) {
      await file.delete();
      return null;
    }
    return file.path;
  }

  /// Downloads audio from [audioUrl] and returns the local file path.
  ///
  /// The file is stored as `song_{songNumber}.mp3`.
  ///
  /// Throws [MediaDownloadException] with:
  /// - [MediaDownloadFailure.noUrl] when [audioUrl] is empty.
  /// - [MediaDownloadFailure.invalidUrl] when [audioUrl] is malformed.
  /// - [MediaDownloadFailure.noInternet] when the device is offline.
  /// - [MediaDownloadFailure.forbidden] on HTTP 401/403.
  /// - [MediaDownloadFailure.notFound] on HTTP 404.
  /// - [MediaDownloadFailure.serverError] on any other non-200 response.
  Future<String> downloadAudio(
    String songNumber,
    String audioUrl,
    String contentLanguage,
  ) async {
    _assertUrl(audioUrl);
    final dir = await _getSongsDirectory();
    final localPath = _audioFilePath(
      dir.path,
      _songKey(songNumber),
      contentLanguage,
    );
    await _downloadToFile(audioUrl, localPath);
    return localPath;
  }

  /// Downloads partition from [partitionUrl] and returns the local file path.
  ///
  /// The file extension is inferred from the URL path (pdf, png, jpg, jpeg,
  /// webp). Falls back to `pdf` when the extension cannot be determined.
  ///
  /// Throws [MediaDownloadException] with the same cases as [downloadAudio].
  Future<String> downloadPartition(
    String songNumber,
    String partitionUrl,
    String contentLanguage,
  ) async {
    _assertUrl(partitionUrl);
    final ext = partitionExtensionFromUrl(partitionUrl);
    final dir = await _getPartitionsDirectory();
    final lang = _normalizedLanguage(contentLanguage);
    final key = _songKey(songNumber);
    final localPath = '${dir.path}/partition_${key}_$lang.$ext';
    await _downloadToFile(partitionUrl, localPath);
    return localPath;
  }

  void _assertUrl(String url) {
    if (url.trim().isEmpty) {
      throw const MediaDownloadException(MediaDownloadFailure.noUrl);
    }
  }

  static const _connectTimeout = Duration(seconds: 20);
  static const _idleTimeout = Duration(seconds: 30);
  static const _maxBytes = 60 * 1024 * 1024;

  /// Streams to `<path>.part` and renames only when complete, so an
  /// interrupted download never leaves a truncated file that looks valid.
  Future<void> _downloadToFile(String url, String localPath) async {
    final Uri uri;
    try {
      uri = Uri.parse(url.trim());
    } on FormatException {
      throw const MediaDownloadException(MediaDownloadFailure.invalidUrl);
    }
    if (uri.scheme != 'https' || uri.host.isEmpty) {
      throw const MediaDownloadException(MediaDownloadFailure.invalidUrl);
    }

    final client = http.Client();
    final part = File('$localPath.part');
    try {
      final response = await client
          .send(http.Request('GET', uri))
          .timeout(_connectTimeout);
      switch (response.statusCode) {
        case 200:
          final declared = response.contentLength;
          if (declared != null && declared > _maxBytes) {
            throw MediaDownloadException(
              MediaDownloadFailure.serverError,
              statusCode: response.statusCode,
            );
          }
          final sink = part.openWrite();
          var received = 0;
          try {
            await for (final chunk in response.stream.timeout(_idleTimeout)) {
              received += chunk.length;
              if (received > _maxBytes) {
                throw MediaDownloadException(
                  MediaDownloadFailure.serverError,
                  statusCode: response.statusCode,
                );
              }
              sink.add(chunk);
            }
          } finally {
            await sink.close();
          }
          if (received == 0 || (declared != null && received != declared)) {
            throw const MediaDownloadException(MediaDownloadFailure.noInternet);
          }
          await part.rename(localPath);
        case 401 || 403:
          throw MediaDownloadException(
            MediaDownloadFailure.forbidden,
            statusCode: response.statusCode,
          );
        case 404:
          throw MediaDownloadException(
            MediaDownloadFailure.notFound,
            statusCode: response.statusCode,
          );
        default:
          throw MediaDownloadException(
            MediaDownloadFailure.serverError,
            statusCode: response.statusCode,
          );
      }
    } on MediaDownloadException {
      rethrow;
    } on SocketException {
      throw const MediaDownloadException(MediaDownloadFailure.noInternet);
    } on TimeoutException {
      throw const MediaDownloadException(MediaDownloadFailure.noInternet);
    } on http.ClientException {
      throw const MediaDownloadException(MediaDownloadFailure.noInternet);
    } finally {
      client.close();
      if (await part.exists()) {
        try {
          await part.delete();
        } on FileSystemException {
          // Best effort: a stale .part is overwritten on the next attempt.
        }
      }
    }
  }

  Future<Directory> _getSongsDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$audioSubdir');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<Directory> _getPartitionsDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$partitionSubdir');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Deletes all downloaded audio files from device storage.
  Future<void> clearDownloadedAudio() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$audioSubdir');
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Deletes all downloaded partition files from device storage.
  Future<void> clearDownloadedPartitions() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$partitionSubdir');
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  String _audioFilePath(
    String dirPath,
    String songKey,
    String contentLanguage,
  ) {
    final lang = _normalizedLanguage(contentLanguage);
    return '$dirPath/song_${songKey}_$lang.$audioExtension';
  }
}

final harmonyForgeMediaServiceProvider = Provider<HarmonyForgeMediaService>(
  (ref) => HarmonyForgeMediaService(),
);
