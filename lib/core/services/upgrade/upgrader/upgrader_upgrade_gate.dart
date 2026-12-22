import 'package:aog_hymns_app/core/navigation/root_navigator.dart';
import 'package:aog_hymns_app/core/services/upgrade/upgrade_policy.dart';
import 'package:aog_hymns_app/core/services/upgrade/upgrader/styled_upgrade_alert.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgrader/upgrader.dart';

/// upgrader-package implementation of the mandatory store update gate.
class UpgraderUpgradeGate extends StatelessWidget {
  const UpgraderUpgradeGate({
    super.key,
    required this.child,
    this.policy = UpgradePolicy.defaults,
  });

  final Widget child;
  final UpgradePolicy policy;

  @override
  Widget build(BuildContext context) {
    return StyledUpgradeAlert(
      navigatorKey: rootNavigatorKey,
      barrierDismissible: policy.barrierDismissible,
      showIgnore: policy.showIgnore,
      showLater: policy.showLater,
      shouldPopScope: () => false,
      upgrader: Upgrader(durationUntilAlertAgain: policy.remindAfter),
      child: child,
    );
  }
}
