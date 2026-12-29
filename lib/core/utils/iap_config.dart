/// Google Play / App Store in-app purchase configuration.
///
/// Create a matching non-consumable product in Google Play Console and
/// App Store Connect using [premiumProductId].
class IapConfig {
  IapConfig._();

  /// Non-consumable product that unlocks the hymnbook for life.
  static const String premiumProductId = 'aog_premium';

  /// Fixed unlock price in XAF (FCFA).
  static const int fixedPriceXaf = 1500;

  /// Display price shown in the paywall and Mobile Money sheet.
  static const String fixedFormattedPrice = '1 500 FCFA';

  static const Set<String> productIds = {premiumProductId};

  /// Unlock flag stored in Keystore / Keychain (AOG-specific; never reuse FGM).
  static const String purchaseStatusKey = 'iap_aog_premium_purchased';

  /// Trial start timestamp in milliseconds since epoch.
  /// Kept for migration of older installs; free preview is disabled.
  static const String trialStartedAtKey = 'aog_trial_started_at_ms';

  /// Free preview length. Zero = unlock required immediately.
  static const Duration trialDuration = Duration.zero;
}
