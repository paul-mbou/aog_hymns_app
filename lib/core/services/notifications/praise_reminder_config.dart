import 'package:aog_hymns_app/core/services/notifications/notification_channel_config.dart';

/// One scheduled praise reminder time (local device clock).
class PraiseReminderSlot {
  const PraiseReminderSlot({required this.hour, required this.minute});

  final int hour;
  final int minute;
}

/// Praise reminder schedule / ID policy (independent of any notifications SDK).
abstract final class PraiseReminderConfig {
  static const String prefsEnabledKey = 'praise_reminders_enabled';

  /// Same key as [DeviceLocaleNotifier] — kept here to avoid a circular import.
  static const String localePrefsKey = 'device_locale';

  static const int daysAhead = 21;

  /// Morning and evening praise reminders (local time).
  static const List<PraiseReminderSlot> slots = [
    PraiseReminderSlot(hour: 5, minute: 0),
    PraiseReminderSlot(hour: 17, minute: 0),
  ];

  /// Legacy single-slot API — prefer [slots].
  static const int hour = 5;
  static const int minute = 0;

  /// Legacy ID range (morning+evening) — cancelled for cleanup.
  static const int legacyIdCount = 28;

  /// ID space reserved for daily praise reminders.
  static const int idBase = 4100;

  static int get scheduledNotificationCount => daysAhead * slots.length;

  static int notificationId({required int dayOffset, required int slotIndex}) =>
      idBase + dayOffset * slots.length + slotIndex;

  static int get cancelIdCount {
    final needed = scheduledNotificationCount;
    return needed > legacyIdCount ? needed : legacyIdCount;
  }

  static const NotificationChannelConfig channel = NotificationChannelConfig(
    // Bumped so existing installs pick up high importance
    // (Android never updates importance on an already-created channel).
    id: 'praise_reminders_v2',
    name: 'Praise reminders',
    description: 'Morning and evening reminders to praise God',
    androidSmallIcon: 'ic_stat_notification',
  );

  /// Previous channel id to delete on upgrade.
  static const String legacyChannelId = 'praise_reminders';
}
