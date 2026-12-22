import 'dart:convert';

import 'package:aog_hymns_app/core/utils/app_links.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

enum DirectUpdateState { none, pending, running, paused, successful, failed }

/// Result of [DirectApkUpdater.install].
enum DirectInstallResult { started, missing, corrupt, needsPermission }

class DirectUpdateManifest {
  const DirectUpdateManifest({
    required this.versionCode,
    required this.apkUrl,
    required this.sha256,
  });

  final int versionCode;
  final String apkUrl;
  final String sha256;

  static final _sha256Pattern = RegExp(r'^[0-9a-fA-F]{64}$');

  /// Returns null unless the manifest is complete and points to our release repo.
  static DirectUpdateManifest? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final code = (json['versionCode'] as num?)?.toInt();
    final url = json['apkUrl'];
    final sha = json['sha256'];
    if (code == null || code <= 0 || url is! String || sha is! String) {
      return null;
    }
    if (!_sha256Pattern.hasMatch(sha)) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != AppLinks.directApkHost ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        uri.hasQuery ||
        uri.hasFragment ||
        !uri.path.startsWith(AppLinks.directApkPathPrefix) ||
        uri.pathSegments.any((s) => s == '.' || s == '..')) {
      return null;
    }
    return DirectUpdateManifest(versionCode: code, apkUrl: url, sha256: sha);
  }
}

class DirectUpdateStatus {
  const DirectUpdateStatus({
    required this.state,
    required this.versionCode,
    required this.downloaded,
    required this.total,
    this.installError,
  });

  static const none = DirectUpdateStatus(
    state: DirectUpdateState.none,
    versionCode: -1,
    downloaded: 0,
    total: -1,
  );

  factory DirectUpdateStatus.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return none;
    final stateName = map['state'] as String? ?? 'none';
    return DirectUpdateStatus(
      state: DirectUpdateState.values.firstWhere(
        (s) => s.name == stateName,
        orElse: () => DirectUpdateState.none,
      ),
      versionCode: (map['versionCode'] as num?)?.toInt() ?? -1,
      downloaded: (map['downloaded'] as num?)?.toInt() ?? 0,
      total: (map['total'] as num?)?.toInt() ?? -1,
      installError: map['installError'] as String?,
    );
  }

  final DirectUpdateState state;
  final int versionCode;
  final int downloaded;
  final int total;
  final String? installError;

  bool get isActive =>
      state == DirectUpdateState.pending ||
      state == DirectUpdateState.running ||
      state == DirectUpdateState.paused;

  /// 0..1, or null while the size is unknown.
  double? get progress =>
      total > 0 ? (downloaded / total).clamp(0.0, 1.0).toDouble() : null;
}

/// Bridge to the Android DownloadManager + PackageInstaller implementation
/// (`DirectApkUpdater.kt`). Direct flavor only.
class DirectApkUpdater {
  const DirectApkUpdater();

  static const _channel = MethodChannel('fgm.direct/installer');
  static const _manifestTimeout = Duration(seconds: 15);

  Future<DirectUpdateManifest?> fetchManifest() async {
    final client = http.Client();
    try {
      final res = await client
          .get(
            Uri.parse(AppLinks.directLatestManifest),
            headers: const {'Cache-Control': 'no-cache'},
          )
          .timeout(_manifestTimeout);
      if (res.statusCode != 200 || res.bodyBytes.length > 16 * 1024) {
        return null;
      }
      return DirectUpdateManifest.tryParse(jsonDecode(res.body));
    } finally {
      client.close();
    }
  }

  Future<DirectUpdateStatus> start(
    DirectUpdateManifest manifest, {
    required String title,
    required String description,
  }) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>(
      'startUpdateDownload',
      {
        'url': manifest.apkUrl,
        'sha256': manifest.sha256,
        'versionCode': manifest.versionCode,
        'title': title,
        'description': description,
      },
    );
    return DirectUpdateStatus.fromMap(map);
  }

  Future<DirectUpdateStatus> status() async {
    final map = await _channel.invokeMapMethod<Object?, Object?>(
      'updateStatus',
    );
    return DirectUpdateStatus.fromMap(map);
  }

  Future<DirectInstallResult> install() async {
    final result = await _channel.invokeMethod<String>('installUpdate');
    return switch (result) {
      'started' => DirectInstallResult.started,
      'corrupt' => DirectInstallResult.corrupt,
      'needs_permission' => DirectInstallResult.needsPermission,
      _ => DirectInstallResult.missing,
    };
  }

  Future<void> clear() => _channel.invokeMethod<void>('clearUpdate');

  Future<void> openInstallPermissionSettings() =>
      _channel.invokeMethod<void>('openInstallPermissionSettings');
}
