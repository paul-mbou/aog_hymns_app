import 'package:flutter/foundation.dart';

/// Queues a notification tap until the hymn list is on screen (after splash).
final class NotificationLaunch {
  NotificationLaunch._();

  static final NotificationLaunch instance = NotificationLaunch._();

  final ValueNotifier<int> revision = ValueNotifier(0);

  String? _hymnNumber;
  bool _pending = false;

  bool get pending => _pending;

  String? get hymnNumber => _hymnNumber;

  void offer({String? hymnNumber}) {
    _hymnNumber = hymnNumber;
    _pending = true;
    revision.value++;
  }

  ({String? hymnNumber})? take() {
    if (!_pending) return null;
    _pending = false;
    final hymn = _hymnNumber;
    _hymnNumber = null;
    return (hymnNumber: hymn);
  }
}
