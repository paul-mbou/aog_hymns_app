/// Compile-time feature toggles for AG Hymns.
///
/// Flip a flag and rebuild to show or hide a surface. Keep related UI/code
/// in place so re-enabling is a one-line change.
abstract final class FeatureFlags {
  /// Sheet music (Partition / Score) tab on the hymn detail screen.
  ///
  /// Set to `true` when partitions are ready to ship again, then restore the
  /// FAQ/About copy that mentions Score / partitions in `app_en.arb` /
  /// `app_fr.arb` and run `./scripts/gen_l10n.sh`.
  static const bool showSheetMusic = false;

  /// Blocking payment gate on app launch.
  static const bool enablePaymentGate = true;
}
