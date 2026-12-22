import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/app/app.dart';
import 'package:aog_hymns_app/app/payment/payment_provider.dart';
import 'package:aog_hymns_app/app/payment/play/play_payment_port.dart';
import 'package:aog_hymns_app/core/bootstrap/app_bootstrap.dart';
import 'package:aog_hymns_app/core/distribution/distribution.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  await AppBootstrap.initialize();
  CrashlyticsService.setKey('distribution_channel', 'play');
  runApp(
    ProviderScope(
      overrides: [
        distributionChannelProvider.overrideWithValue(DistributionChannel.play),
        paymentPortProvider.overrideWith((ref) {
          final port = PlayPaymentPort(ref.watch(localEntitlementsProvider));
          ref.onDispose(port.dispose);
          return port;
        }),
      ],
      child: const HymnApp(),
    ),
  );
}
