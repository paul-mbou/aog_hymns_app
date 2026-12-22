import 'package:aog_hymns_app/core/services/notifications/notification_channel_config.dart';

/// FCM topics and Android channel for important app announcements.
abstract final class FcmConfig {
  static const String prefsEnabledKey = 'fcm_announcements_enabled';

  /// All installs that opted in.
  static const String topicAll = 'fgm_hymnals';

  static const String topicEn = 'fgm_hymnals_en';
  static const String topicFr = 'fgm_hymnals_fr';

  static const NotificationChannelConfig channel = NotificationChannelConfig(
    id: 'fcm_announcements',
    name: 'Important announcements',
    description: 'App and hymnbook updates',
    androidSmallIcon: 'ic_stat_notification',
  );

  static String languageTopic(String localeCode) =>
      localeCode == 'fr' ? topicFr : topicEn;

  static String otherLanguageTopic(String localeCode) =>
      localeCode == 'fr' ? topicEn : topicFr;
}
