import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How this binary is distributed. Set from the flavor entrypoint.
enum DistributionChannel {
  /// Google Play / App Store billing.
  play,

  /// Sideloaded APK (Payunit Mobile Money).
  direct,
}

final distributionChannelProvider = Provider<DistributionChannel>((ref) {
  return DistributionChannel.play;
});

final isDirectDistributionProvider = Provider<bool>((ref) {
  return ref.watch(distributionChannelProvider) == DistributionChannel.direct;
});
