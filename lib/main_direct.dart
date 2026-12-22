import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/app/app.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_apk_upgrade_gate.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_payment_port.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_uninstall_play.dart';
import 'package:aog_hymns_app/app/payment/payment_provider.dart';
import 'package:aog_hymns_app/core/bootstrap/app_bootstrap.dart';
import 'package:aog_hymns_app/core/distribution/app_shell.dart';
import 'package:aog_hymns_app/core/distribution/distribution.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  await AppBootstrap.initialize();
  CrashlyticsService.setKey('distribution_channel', 'direct');

  runApp(
    ProviderScope(
      overrides: [
        distributionChannelProvider.overrideWithValue(
          DistributionChannel.direct,
        ),
        paymentPortProvider.overrideWith((ref) {
          final port = DirectPaymentPort(
            entitlements: ref.watch(localEntitlementsProvider),
          );
          ref.onDispose(port.dispose);
          return port;
        }),
        appShellBuilderProvider.overrideWithValue(
          (child) => DirectApkUpgradeGate(
            child: DirectUninstallPlayPrompt(child: child),
          ),
        ),
      ],
      child: const HymnApp(),
    ),
  );
}
