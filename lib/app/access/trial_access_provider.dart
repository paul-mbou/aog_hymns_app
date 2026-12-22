import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/app/access/trial_access.dart';
import 'package:aog_hymns_app/app/payment/payment_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trialStartedAtProvider = FutureProvider<DateTime?>((ref) async {
  return ref.read(localEntitlementsProvider).trialStartedAt();
});

final currentTrialAccessProvider = Provider<TrialAccess>((ref) {
  final purchase = ref.watch(purchaseProvider);
  final startedAsync = ref.watch(trialStartedAtProvider);
  final started = switch (startedAsync) {
    AsyncData(:final value) => value,
    _ => null,
  };
  return TrialAccess(
    purchased: purchase.hasPremiumAccess,
    accessResolved: purchase.localAccessResolved,
    startedAt: started,
    now: DateTime.now(),
  );
});

/// Starts the temporary-access clock after hymns are available. Idempotent.
///
/// [isMounted] must be checked after the async write: [WidgetRef] is unsafe
/// once the calling widget is disposed (hot restart / leaving splash).
Future<void> ensureTrialStarted(
  WidgetRef ref, {
  required bool Function() isMounted,
}) async {
  final entitlements = ref.read(localEntitlementsProvider);
  await entitlements.ensureTrialStarted();
  if (!isMounted()) return;
  ref.invalidate(trialStartedAtProvider);
}
