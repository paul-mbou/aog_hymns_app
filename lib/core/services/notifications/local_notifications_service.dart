import 'package:aog_hymns_app/core/services/notifications/notification_channel_config.dart';

/// Port for local / scheduled notifications (plugin-agnostic).
abstract interface class LocalNotificationsService {
  Future<void> initialize(NotificationChannelConfig channel);

  Future<bool> requestPermissionIfNeeded();

  Future<void> cancelIds(Iterable<int> ids);

  /// Schedule [when] in the device local timezone.
  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    String? payload,
  });

  DateTime nowLocal();

  /// Local wall-clock occurrence if strictly after [nowLocal], else `null`.
  DateTime? occurrenceIfFuture({
    required DateTime baseDay,
    required int hour,
    required int minute,
  });
}
