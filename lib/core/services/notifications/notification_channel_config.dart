/// SDK-agnostic notification channel description.
class NotificationChannelConfig {
  const NotificationChannelConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.androidSmallIcon,
  });

  final String id;
  final String name;
  final String description;

  /// Drawable name only (no `@drawable/` prefix).
  final String androidSmallIcon;
}
