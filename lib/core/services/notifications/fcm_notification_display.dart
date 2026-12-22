import 'package:aog_hymns_app/core/services/notifications/fcm_config.dart';
import 'package:aog_hymns_app/core/services/notifications/flutter_local_notifications/fln_local_notifications_service.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_payload.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Shows an FCM payload with [flutter_local_notifications] (foreground / data-only).
abstract final class FcmNotificationDisplay {
  static Future<void> show(RemoteMessage message) async {
    if (kIsWeb) return;
    final title = message.notification?.title ?? message.data['title'] ?? '';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    if (title.toString().trim().isEmpty && body.toString().trim().isEmpty) {
      return;
    }

    final fln = FlnLocalNotificationsService.instance;
    await fln.initialize(FcmConfig.channel);
    await fln.ensureChannel(FcmConfig.channel);
    await fln.showNow(
      id: message.hashCode.abs() % 100000,
      title: title.toString(),
      body: body.toString(),
      payload: NotificationPayload.encode(
        NotificationPayload.fromData(message.data),
      ),
      channel: FcmConfig.channel,
    );
  }
}
