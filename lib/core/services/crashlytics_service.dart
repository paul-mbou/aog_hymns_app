import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Central Crashlytics wrapper: fatal handlers + PII-free payment telemetry.
///
/// Safe in tests and when Firebase is not initialized (no-ops cleanly).
abstract final class CrashlyticsService {
  static bool _initialized = false;

  static FirebaseCrashlytics? get _instance {
    if (kIsWeb || Firebase.apps.isEmpty) return null;
    try {
      return FirebaseCrashlytics.instance;
    } catch (_) {
      return null;
    }
  }

  /// Wires Flutter + platform uncaught error handlers once after [Firebase.initializeApp].
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    final crashlytics = _instance;
    if (crashlytics == null) return;

    try {
      // Keep Crashlytics clean of local debug sessions while capturing all
      // profile/release crashes and non-fatal payment incidents.
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        unawaited(crashlytics.recordFlutterFatalError(details));
      };

      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        if (kDebugMode) {
          debugPrint('Uncaught platform error: $error\n$stack');
          return false;
        }
        unawaited(crashlytics.recordError(error, stack, fatal: true));
        return true;
      };
    } catch (e) {
      if (kDebugMode) debugPrint('Crashlytics init skipped: $e');
    }
  }

  /// Sets a non-PII contextual key (e.g. flavor, payment status).
  static void setKey(String key, Object value) {
    final crashlytics = _instance;
    if (crashlytics == null) return;
    unawaited(crashlytics.setCustomKey(key, value).catchError((_) {}));
  }

  /// Associates an opaque Firebase UID (never email or phone) with reports.
  static void setUserId(String? uid) {
    final crashlytics = _instance;
    if (crashlytics == null) return;
    unawaited(
      crashlytics.setUserIdentifier(uid?.trim() ?? '').catchError((_) {}),
    );
  }

  /// Adds a scrubbed breadcrumb to the Crashlytics log buffer.
  static void logBreadcrumb(
    String stage, [
    Map<String, Object?> details = const {},
  ]) {
    final crashlytics = _instance;
    if (crashlytics == null) return;
    final formatted = formatPaymentEvent(stage, details);
    unawaited(crashlytics.log(formatted).catchError((_) {}));
  }

  /// Records a non-fatal error (e.g. payment failure, timeout, settle error).
  static void recordNonFatal(
    String reason,
    Object error, [
    StackTrace? stackTrace,
    Map<String, Object?> details = const {},
  ]) {
    final crashlytics = _instance;
    if (crashlytics == null) return;
    if (details.isNotEmpty) {
      unawaited(
        crashlytics.log(formatPaymentEvent(reason, details)).catchError((_) {}),
      );
    }
    unawaited(
      crashlytics
          .recordError(
            error,
            stackTrace ?? StackTrace.current,
            reason: reason,
            fatal: false,
          )
          .catchError((_) {}),
    );
  }

  /// Formats a stage + sanitized key/value pairs for logs and breadcrumbs.
  static String formatPaymentEvent(
    String stage, [
    Map<String, Object?> details = const {},
  ]) {
    final facts = details.entries
        .where((e) => e.value != null)
        .map((e) => '${e.key}=${e.value}')
        .join(' ');
    return facts.isEmpty ? '[PAY] $stage' : '[PAY] $stage | $facts';
  }
}

/// `682372535` -> `6******35`: enough to recognize a number, never PII.
String maskPhoneForLog(String? phone) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  if (digits.length < 4) return digits.isEmpty ? 'none' : '***';
  return '${digits[0]}${'*' * (digits.length - 3)}${digits.substring(digits.length - 2)}';
}

/// `user@gmail.com` -> `us***@gmail.com`.
String maskEmailForLog(String? email) {
  final value = (email ?? '').trim();
  final at = value.indexOf('@');
  if (at < 1) return value.isEmpty ? 'none' : '***';
  final visible = at < 2 ? at : 2;
  return '${value.substring(0, visible)}***${value.substring(at)}';
}
