import 'package:aog_hymns_app/core/services/notifications/fcm_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fcmAnnouncementsProvider =
    NotifierProvider<FcmAnnouncementsNotifier, bool>(
      FcmAnnouncementsNotifier.new,
    );

class FcmAnnouncementsNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    state = await FcmService.instance.isEnabled();
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await FcmService.instance.setEnabled(enabled);
  }
}
