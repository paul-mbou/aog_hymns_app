import 'package:aog_hymns_app/core/services/upgrade/upgrade_gate.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AppShellBuilder = Widget Function(Widget child);

/// Default shell wraps the Play Store upgrader. Direct flavor overrides this
/// so PackageInstaller code never enters the Play compile graph.
final appShellBuilderProvider = Provider<AppShellBuilder>((ref) {
  return (child) => UpgradeGate(child: child);
});
