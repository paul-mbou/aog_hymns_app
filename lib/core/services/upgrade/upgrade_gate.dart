import 'package:aog_hymns_app/core/services/upgrade/upgrade_policy.dart';
import 'package:aog_hymns_app/core/services/upgrade/upgrader/upgrader_upgrade_gate.dart';
import 'package:material_ui/material_ui.dart';

/// App-facing upgrade prompt. Screens/app shell depend on this —
/// not on the upgrader package.
class UpgradeGate extends StatelessWidget {
  const UpgradeGate({
    super.key,
    required this.child,
    this.policy = UpgradePolicy.defaults,
  });

  final Widget child;
  final UpgradePolicy policy;

  @override
  Widget build(BuildContext context) {
    return UpgraderUpgradeGate(policy: policy, child: child);
  }
}
