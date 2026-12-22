import 'dart:async';
import 'dart:developer' as developer;

import 'package:aog_hymns_app/app/payment/direct/direct_apk_updater.dart';
import 'package:aog_hymns_app/app/splash/splash_completion.dart';
import 'package:aog_hymns_app/core/navigation/root_navigator.dart';
import 'package:aog_hymns_app/core/utils/app_links.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Sideload updates from GitHub Releases. Direct flavor only.
///
/// The APK is downloaded by Android's DownloadManager (keeps going in
/// background / after the app is closed) and installed via PackageInstaller.
class DirectApkUpgradeGate extends StatefulWidget {
  const DirectApkUpgradeGate({
    super.key,
    required this.child,
    this.updater = const DirectApkUpdater(),
  });

  final Widget child;
  final DirectApkUpdater updater;

  @override
  State<DirectApkUpgradeGate> createState() => _DirectApkUpgradeGateState();
}

class _DirectApkUpgradeGateState extends State<DirectApkUpgradeGate>
    with WidgetsBindingObserver {
  static const _pollInterval = Duration(seconds: 3);

  DirectApkUpdater get _updater => widget.updater;

  int _localCode = 0;
  bool _ready = false;
  bool _dialogOpen = false;
  bool _awaitingPermission = false;
  bool _installPrompted = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_guard(_start));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      // Binder calls while cached make Android kill the process; the
      // DownloadManager keeps going on its own and we re-query on resume.
      _stopPolling();
      return;
    }
    if (!_ready) return;
    if (_awaitingPermission) {
      _awaitingPermission = false;
      unawaited(_guard(_install));
    } else {
      unawaited(_guard(_onResume));
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e, st) {
      if (kDebugMode) debugPrint('direct.update failed: $e\n$st');
      developer.log(
        'Direct update step failed',
        name: 'direct.update',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<void> _start() async {
    final info = await PackageInfo.fromPlatform();
    _localCode = int.tryParse(info.buildNumber) ?? 0;

    var status = await _updater.status();
    if (status.versionCode > 0 && status.versionCode <= _localCode) {
      await _updater.clear();
      status = DirectUpdateStatus.none;
    }

    DirectUpdateManifest? manifest;
    try {
      manifest = await _updater.fetchManifest();
    } on Object {
      manifest = null; // Offline: an already downloaded APK is still usable.
    }

    // Splash uses pushReplacement; showing earlier would dismiss the dialogs.
    await waitForSplashCompleted();
    if (!mounted) return;
    _ready = true;

    final hasNewer = manifest != null && manifest.versionCode > _localCode;
    final sameRelease =
        manifest == null || status.versionCode == manifest.versionCode;

    if (status.versionCode > _localCode && sameRelease) {
      if (status.state == DirectUpdateState.successful) {
        await _offerInstall();
        return;
      }
      if (status.isActive) {
        _startPolling();
        return;
      }
    }
    if (hasNewer) await _offerDownload(manifest);
  }

  Future<void> _onResume() async {
    if (_dialogOpen) return;
    final status = await _updater.status();
    if (status.versionCode <= _localCode) return;
    if (status.state == DirectUpdateState.successful && !_installPrompted) {
      await _offerInstall();
    } else if (status.isActive) {
      _startPolling();
    }
  }

  void _startPolling() {
    _poll ??= Timer.periodic(_pollInterval, (_) {
      if (_dialogOpen) return;
      unawaited(_guard(_pollOnce));
    });
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  Future<void> _pollOnce() async {
    final status = await _updater.status();
    if (status.isActive) return;
    _stopPolling();
    if (!mounted) return;
    switch (status.state) {
      case DirectUpdateState.successful:
        await _offerInstall();
      case DirectUpdateState.failed:
        await _showFailure(installFailed: false);
      default:
        break;
    }
  }

  Future<T?> _dialog<T>(
    WidgetBuilder builder, {
    bool dismissible = true,
  }) async {
    final navContext = rootNavigatorKey.currentContext;
    if (_dialogOpen || navContext == null || !navContext.mounted) return null;
    _dialogOpen = true;
    try {
      return await showDialog<T>(
        context: navContext,
        useRootNavigator: true,
        barrierDismissible: dismissible,
        builder: builder,
      );
    } finally {
      _dialogOpen = false;
    }
  }

  Future<void> _offerDownload(DirectUpdateManifest manifest) async {
    final go = await _dialog<bool>((ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return AlertDialog(
        title: Text(l10n.directUpdateTitle),
        content: Text(l10n.directUpdateBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.directUpdateLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.directUpdateNow),
          ),
        ],
      );
    });
    if (go == true) await _download(manifest);
  }

  Future<void> _download(DirectUpdateManifest manifest) async {
    final navContext = rootNavigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;
    final l10n = AppLocalizations.of(navContext)!;

    try {
      await _updater.start(
        manifest,
        title: l10n.directUpdateDownloadingTitle,
        description: l10n.directUpdateTitle,
      );
    } on PlatformException {
      // DownloadManager disabled on this device: fall back to the website.
      await _showFailure(installFailed: false);
      return;
    }

    final finalState = await _dialog<DirectUpdateState>(
      (ctx) => _DownloadProgressDialog(updater: _updater),
      dismissible: false,
    );
    switch (finalState) {
      case DirectUpdateState.successful:
        await _install();
      case DirectUpdateState.failed || DirectUpdateState.none:
        await _showFailure(installFailed: false, retry: manifest);
      default:
        _startPolling(); // Hidden: keep watching while the app is open.
    }
  }

  Future<void> _offerInstall() async {
    _installPrompted = true;
    final go = await _dialog<bool>((ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return AlertDialog(
        title: Text(l10n.directUpdateReadyTitle),
        content: Text(l10n.directUpdateReadyBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.directUpdateLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.directUpdateInstall),
          ),
        ],
      );
    });
    if (go == true) await _install();
  }

  Future<void> _install() async {
    final DirectInstallResult result;
    try {
      result = await _updater.install();
    } on PlatformException {
      await _showFailure(installFailed: true);
      return;
    }
    switch (result) {
      case DirectInstallResult.started:
        break; // The system confirmation screen takes over.
      case DirectInstallResult.needsPermission:
        await _askInstallPermission();
      case DirectInstallResult.corrupt || DirectInstallResult.missing:
        await _showFailure(installFailed: false);
    }
  }

  Future<void> _askInstallPermission() async {
    final go = await _dialog<bool>((ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return AlertDialog(
        title: Text(l10n.directUpdatePermissionTitle),
        content: Text(l10n.directUpdatePermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.directUpdateLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.directUpdateOpenSettings),
          ),
        ],
      );
    });
    if (go != true) return;
    _awaitingPermission = true;
    await _updater.openInstallPermissionSettings();
  }

  Future<void> _showFailure({
    required bool installFailed,
    DirectUpdateManifest? retry,
  }) async {
    final action = await _dialog<_FailureAction>((ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return AlertDialog(
        title: Text(l10n.directUpdateTitle),
        content: Text(
          installFailed
              ? l10n.directUpdateInstallFailed
              : l10n.directUpdateFailed,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, _FailureAction.website),
            child: Text(l10n.directUpdateWebsite),
          ),
          if (retry != null)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, _FailureAction.retry),
              child: Text(l10n.directUpdateRetry),
            )
          else
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.directUpdateLater),
            ),
        ],
      );
    });
    switch (action) {
      case _FailureAction.retry when retry != null:
        await _updater.clear();
        await _download(retry);
      case _FailureAction.website:
        await launchUrl(
          Uri.parse(AppLinks.directApkDownload),
          mode: LaunchMode.externalApplication,
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

enum _FailureAction { retry, website }

/// Polls the native DownloadManager; pops with the final state, or null when
/// the user chooses to continue in background.
class _DownloadProgressDialog extends StatefulWidget {
  const _DownloadProgressDialog({required this.updater});

  final DirectApkUpdater updater;

  @override
  State<_DownloadProgressDialog> createState() =>
      _DownloadProgressDialogState();
}

class _DownloadProgressDialogState extends State<_DownloadProgressDialog>
    with WidgetsBindingObserver {
  Timer? _timer;
  DirectUpdateStatus _status = DirectUpdateStatus.none;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
    _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startTimer();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final DirectUpdateStatus status;
    try {
      status = await widget.updater.status();
    } on PlatformException {
      return;
    }
    if (!mounted) return;
    if (status.state == DirectUpdateState.successful ||
        status.state == DirectUpdateState.failed ||
        status.state == DirectUpdateState.none) {
      _timer?.cancel();
      Navigator.pop(context, status.state);
      return;
    }
    setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progress = _status.progress;
    final waiting = _status.state == DirectUpdateState.paused;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(l10n.directUpdateDownloadingTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text(
              waiting
                  ? l10n.directUpdateWaitingNetwork
                  : progress == null
                  ? ''
                  : l10n.directUpdateProgress((progress * 100).round()),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(l10n.directUpdateDownloadingBody),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.directUpdateHide),
          ),
        ],
      ),
    );
  }
}
