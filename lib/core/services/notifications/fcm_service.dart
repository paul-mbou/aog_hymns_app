import 'dart:async';

import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:aog_hymns_app/core/services/notifications/fcm_config.dart';
import 'package:aog_hymns_app/core/services/notifications/fcm_notification_display.dart';
import 'package:aog_hymns_app/core/services/notifications/flutter_local_notifications/fln_local_notifications_service.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_launch.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_payload.dart';
import 'package:aog_hymns_app/core/services/notifications/praise_reminder_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Must be a top-level function. Android/iOS already display *notification*
/// messages in the background; this handles data-only payloads.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (message.notification != null) return;
  await FcmNotificationDisplay.show(message);
}

/// Firebase Cloud Messaging: permission, topics, foreground display.
class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  bool _initialized = false;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;
  StreamSubscription<String>? _registrationSub;
  String? _installationId;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    try {
      await FlnLocalNotificationsService.instance.ensureChannel(
        FcmConfig.channel,
      );

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );

      _foregroundSub = FirebaseMessaging.onMessage.listen((message) {
        // iOS presents the system banner when [alert] is enabled above.
        if (!kIsWeb &&
            defaultTargetPlatform == TargetPlatform.iOS &&
            message.notification != null) {
          return;
        }
        unawaited(FcmNotificationDisplay.show(message));
      });

      // [register] in [syncSubscriptions] can re-emit the same ID; only resync
      // when it actually changes to avoid a register → sync loop.
      _registrationSub = FirebaseMessaging.instance.onRegistered.listen((fid) {
        if (kDebugMode) debugPrint('FCM installation ID: $fid');
        if (fid == _installationId) return;
        _installationId = fid;
        unawaited(syncSubscriptions());
      });

      _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _onOpened(initial);

      await syncSubscriptions();
    } catch (e, st) {
      _initialized = false;
      CrashlyticsService.recordNonFatal('fcm.init', e, st);
    }
  }

  void _onOpened(RemoteMessage message) {
    NotificationLaunch.instance.offer(
      hymnNumber: NotificationPayload.fromData(message.data),
    );
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(FcmConfig.prefsEnabledKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(FcmConfig.prefsEnabledKey, enabled);
    await syncSubscriptions();
  }

  /// Subscribe or unsubscribe according to the Settings toggle and locale.
  Future<void> syncSubscriptions() async {
    if (kIsWeb) return;
    try {
      if (!await isEnabled()) {
        await _unsubscribeAll();
        return;
      }

      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return;
      }

      await FirebaseMessaging.instance.register();
      await FirebaseMessaging.instance.subscribeToTopic(FcmConfig.topicAll);

      final locale = await _localeCode();
      await FirebaseMessaging.instance.subscribeToTopic(
        FcmConfig.languageTopic(locale),
      );
      await FirebaseMessaging.instance.unsubscribeFromTopic(
        FcmConfig.otherLanguageTopic(locale),
      );
    } catch (e, st) {
      debugPrint('FCM sync failed: $e\n$st');
    }
  }

  Future<void> _unsubscribeAll() async {
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(FcmConfig.topicAll);
      await FirebaseMessaging.instance.unsubscribeFromTopic(FcmConfig.topicEn);
      await FirebaseMessaging.instance.unsubscribeFromTopic(FcmConfig.topicFr);
    } catch (e, st) {
      debugPrint('FCM unsubscribe failed: $e\n$st');
    }
  }

  Future<String> _localeCode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(PraiseReminderConfig.localePrefsKey);
    if (saved == 'fr' || saved == 'en') return saved!;
    for (final locale in PlatformDispatcher.instance.locales) {
      final code = locale.languageCode.toLowerCase();
      if (code == 'fr' || code == 'en') return code;
    }
    return 'en';
  }

  void dispose() {
    _foregroundSub?.cancel();
    _openedSub?.cancel();
    _registrationSub?.cancel();
  }
}
