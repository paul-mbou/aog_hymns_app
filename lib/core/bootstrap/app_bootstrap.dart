import 'dart:async';

import 'package:aog_hymns_app/core/bootstrap/system_ui_bootstrap.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:aog_hymns_app/core/services/notifications/fcm_service.dart';
import 'package:aog_hymns_app/core/services/notifications/praise_notification_service.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Orchestrates app startup. [initialize] must stay cheap so the native
/// Android launch screen can hand off to Flutter immediately.
abstract final class AppBootstrap {
  static Future<void>? _deferred;

  /// Only work that must finish before [runApp] (binding, system UI, Firebase).
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SystemUiBootstrap.configure();

    // Platform config comes from native files (e.g. google-services.json).
    // Hymns are offline; Firebase is optional (FCM / Crashlytics / Direct auth).
    try {
      await Firebase.initializeApp();
      await CrashlyticsService.initialize();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e, st) {
      debugPrint('Firebase init skipped: $e\n$st');
    }
  }

  /// Fonts, prefs, and notifications — run while the Flutter splash is visible.
  /// Never throws so the splash screen can always transition into the app.
  static Future<void> completeDeferred() {
    return _deferred ??= _runDeferred().catchError((Object e, StackTrace st) {
      _deferred = null;
      CrashlyticsService.recordNonFatal('bootstrap.deferred', e, st);
    });
  }

  static Future<void> _runDeferred() async {
    await _runStep('bootstrap.shared_prefs', SharedPreferences.getInstance);
    await Future.wait<void>([
      _runStep('bootstrap.fonts', AppFonts.preload),
      _runStep(
        'bootstrap.praise_init',
        PraiseNotificationService.instance.init,
      ),
    ]);

    unawaited(_runStep('bootstrap.fcm_init', FcmService.instance.init));
    unawaited(
      _runStep(
        'bootstrap.praise_sync',
        PraiseNotificationService.instance.syncSchedule,
      ),
    );
  }

  static Future<void> _runStep(
    String reason,
    Future<void> Function() task,
  ) async {
    try {
      await task();
    } catch (e, st) {
      CrashlyticsService.recordNonFatal(reason, e, st);
    }
  }
}
