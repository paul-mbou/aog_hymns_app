import 'package:aog_hymns_app/core/services/notifications/flutter_local_notifications/fln_local_notifications_service.dart';
import 'package:aog_hymns_app/core/services/notifications/local_notifications_service.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_payload.dart';
import 'package:aog_hymns_app/core/services/notifications/praise_messages.dart';
import 'package:aog_hymns_app/core/services/notifications/praise_reminder_config.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Domain orchestrator for daily praise reminders.
///
/// Depends on [LocalNotificationsService] — not on any concrete plugin.
class PraiseNotificationService {
  PraiseNotificationService._({LocalNotificationsService? notifications})
    : _notifications = notifications ?? FlnLocalNotificationsService.instance;

  static final PraiseNotificationService instance =
      PraiseNotificationService._();

  LocalNotificationsService _notifications;

  /// Swap the notifications backend (tests / alternate plugin).
  void bind(LocalNotificationsService service) => _notifications = service;

  static String get prefsEnabledKey => PraiseReminderConfig.prefsEnabledKey;

  Future<void> init() async {
    await _notifications.initialize(PraiseReminderConfig.channel);
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(PraiseReminderConfig.prefsEnabledKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PraiseReminderConfig.prefsEnabledKey, enabled);
    if (enabled) {
      await scheduleReminders();
    } else {
      await cancelReminders();
    }
  }

  /// Language + day of the last full reschedule. Rescheduling ~40
  /// notifications on every cold start is wasted work.
  static const _scheduleKeyPref = 'praise_schedule_key';

  /// Call on app start (and after locale change) to keep the schedule fresh.
  Future<void> syncSchedule() async {
    if (!await isEnabled()) {
      await cancelReminders();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_scheduleKeyPref) == await _scheduleKey()) return;
    await scheduleReminders();
  }

  Future<String> _scheduleKey() async {
    final french = await _isFrenchLocale();
    final now = DateTime.now();
    return '${french ? 'fr' : 'en'}|${now.year}-${now.month}-${now.day}';
  }

  Future<void> cancelReminders() async {
    final ids = List.generate(
      PraiseReminderConfig.cancelIdCount,
      (i) => PraiseReminderConfig.idBase + i,
    );
    await _notifications.cancelIds(ids);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scheduleKeyPref);
  }

  Future<void> scheduleReminders() async {
    if (kIsWeb) return;

    await _notifications.requestPermissionIfNeeded();
    await cancelReminders();

    final french = await _isFrenchLocale();
    final now = _notifications.nowLocal();
    const slots = PraiseReminderConfig.slots;

    for (var day = 0; day < PraiseReminderConfig.daysAhead; day++) {
      final date = now.add(Duration(days: day));
      for (var slot = 0; slot < slots.length; slot++) {
        final reminder = slots[slot];
        final when = _notifications.occurrenceIfFuture(
          baseDay: date,
          hour: reminder.hour,
          minute: reminder.minute,
        );
        if (when == null) continue;

        final message = _messageForSlot(when, evening: slot.isOdd);
        final body = message.bodyFor(french);
        final hymn = hymnNumberInPraiseMessage(message);

        await _notifications.scheduleAt(
          id: PraiseReminderConfig.notificationId(
            dayOffset: day,
            slotIndex: slot,
          ),
          title: message.titleFor(french),
          body: body,
          when: when,
          payload: NotificationPayload.encode(hymn),
        );
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scheduleKeyPref, await _scheduleKey());
  }

  PraiseMessage _messageForSlot(DateTime when, {required bool evening}) {
    final dayIndex = DateTime(
      when.year,
      when.month,
      when.day,
    ).difference(DateTime.utc(2020, 1, 1)).inDays;
    final offset = evening ? 1 : 0;
    final index = (dayIndex.abs() + offset) % kPraiseMessages.length;
    return kPraiseMessages[index];
  }

  Future<bool> _isFrenchLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(PraiseReminderConfig.localePrefsKey);
    if (saved == 'fr') return true;
    if (saved == 'en') return false;
    for (final locale in PlatformDispatcher.instance.locales) {
      final code = locale.languageCode.toLowerCase();
      if (code == 'fr') return true;
      if (code == 'en') return false;
    }
    return false;
  }
}
