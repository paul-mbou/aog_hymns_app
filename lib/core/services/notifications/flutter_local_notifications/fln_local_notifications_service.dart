import 'dart:io';

import 'package:aog_hymns_app/core/services/notifications/local_notifications_service.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_channel_config.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_launch.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_payload.dart';
import 'package:aog_hymns_app/core/services/notifications/praise_reminder_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
void _onLocalNotificationTap(NotificationResponse response) {
  NotificationLaunch.instance.offer(
    hymnNumber: NotificationPayload.parseHymnNumber(response.payload),
  );
}

/// [flutter_local_notifications] + timezone implementation of the port.
final class FlnLocalNotificationsService implements LocalNotificationsService {
  FlnLocalNotificationsService._();

  static final FlnLocalNotificationsService instance =
      FlnLocalNotificationsService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  NotificationChannelConfig? _channel;

  @override
  Future<void> initialize(NotificationChannelConfig channel) async {
    if (_initialized) return;
    _channel = channel;

    if (kIsWeb) {
      _initialized = true;
      return;
    }

    tzdata.initializeTimeZones();
    await _configureLocalTimeZone();

    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    // Prefer the dedicated status-bar glyph; fall back to the launcher icon
    // when the drawable is missing (avoids crashing splash on first install).
    Future<void> initAndroid(String icon) {
      return _plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(icon),
          iOS: iosInit,
        ),
        onDidReceiveNotificationResponse: _onLocalNotificationTap,
      );
    }

    try {
      await initAndroid('ic_stat_notification');
    } catch (_) {
      await initAndroid('@mipmap/ic_launcher');
    }
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      NotificationLaunch.instance.offer(
        hymnNumber: NotificationPayload.parseHymnNumber(
          launch!.notificationResponse?.payload,
        ),
      );
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.deleteNotificationChannel(
      channelId: PraiseReminderConfig.legacyChannelId,
    );
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        channel.id,
        channel.name,
        description: channel.description,
        importance: Importance.high,
      ),
    );

    _initialized = true;
  }

  /// Creates [channel] on Android (safe to call after [initialize]).
  Future<void> ensureChannel(NotificationChannelConfig channel) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await initialize(channel);
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        channel.id,
        channel.name,
        description: channel.description,
        importance: Importance.high,
      ),
    );
  }

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    String? payload,
    NotificationChannelConfig? channel,
  }) async {
    if (kIsWeb) return;
    await _ensureInit();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _detailsFor(body, channel: channel ?? _channel!),
      payload: payload,
    );
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Douala'));
      } catch (_) {
        // Keep package default.
      }
    }
  }

  NotificationDetails _detailsFor(
    String body, {
    NotificationChannelConfig? channel,
  }) {
    channel ??= _channel!;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        icon: channel.androidSmallIcon,
        color: const Color(0xFF000000),
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentBanner: true,
        presentList: true,
      ),
    );
  }

  Future<void> _ensureInit() async {
    if (!_initialized) {
      await initialize(PraiseReminderConfig.channel);
    }
  }

  @override
  Future<bool> requestPermissionIfNeeded() async {
    if (kIsWeb) return false;
    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    }
    if (Platform.isIOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  @override
  Future<void> cancelIds(Iterable<int> ids) async {
    await _ensureInit();
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
  }

  @override
  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    String? payload,
  }) async {
    if (kIsWeb) return;
    await _ensureInit();

    final scheduled = when is tz.TZDateTime
        ? when
        : tz.TZDateTime(
            tz.local,
            when.year,
            when.month,
            when.day,
            when.hour,
            when.minute,
            when.second,
          );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: _detailsFor(body),
      payload: payload,
    );
  }

  @override
  DateTime nowLocal() => tz.TZDateTime.now(tz.local);

  @override
  DateTime? occurrenceIfFuture({
    required DateTime baseDay,
    required int hour,
    required int minute,
  }) {
    final now = nowLocal();
    final scheduled = tz.TZDateTime(
      tz.local,
      baseDay.year,
      baseDay.month,
      baseDay.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) return null;
    return scheduled;
  }
}
