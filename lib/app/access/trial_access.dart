import 'package:aog_hymns_app/core/config/feature_flags.dart';
import 'package:aog_hymns_app/core/utils/iap_config.dart';

/// Pure unlock rules (no I/O). Clock is injectable for tests.
///
/// Free preview is disabled ([IapConfig.trialDuration] is zero): access requires
/// purchase. [accessResolved] avoids flashing the paywall before local
/// entitlement is read.
class TrialAccess {
  const TrialAccess({
    required this.purchased,
    required this.startedAt,
    required this.now,
    this.accessResolved = true,
    this.duration = IapConfig.trialDuration,
  });

  final bool purchased;
  final DateTime? startedAt;
  final DateTime now;
  final bool accessResolved;
  final Duration duration;

  bool get hasStarted => startedAt != null;

  bool get isInTrial {
    if (!accessResolved || purchased || startedAt == null) return false;
    if (duration <= Duration.zero) return false;
    return now.difference(startedAt!) < duration;
  }

  bool get isExpired {
    if (!accessResolved || purchased) return false;
    if (duration <= Duration.zero) return true;
    if (startedAt == null) return false;
    return now.difference(startedAt!) >= duration;
  }

  bool get isUnlocked => purchased || isInTrial;

  bool get showTrialBanner => isInTrial;

  /// Blocking paywall as soon as we know the device is not unlocked.
  bool get showPaywall =>
      FeatureFlags.enablePaymentGate && accessResolved && !purchased;

  Duration get remaining {
    if (startedAt == null || duration <= Duration.zero) return Duration.zero;
    final left = duration - now.difference(startedAt!);
    return left.isNegative ? Duration.zero : left;
  }
}
