/// Policy for in-app upgrade prompts (SDK-agnostic).
///
/// Defaults force the user onto the store: no Later / Ignore, no tap-outside,
/// and the alert is shown again immediately if they leave and return.
class UpgradePolicy {
  const UpgradePolicy({
    this.remindAfter = Duration.zero,
    this.barrierDismissible = false,
    this.showLater = false,
    this.showIgnore = false,
  });

  final Duration remindAfter;
  final bool barrierDismissible;
  final bool showLater;
  final bool showIgnore;

  static const UpgradePolicy defaults = UpgradePolicy();
}
