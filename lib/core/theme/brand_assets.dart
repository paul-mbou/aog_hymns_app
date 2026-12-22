import 'package:flutter/widgets.dart';

/// Localized brand image assets (crest logo).
abstract final class BrandAssets {
  static const String logoEn = 'assets/logo_en.png';
  static const String logoFr = 'assets/logo_fr.png';

  /// Fallback / launcher icon source (English crest).
  static const String logoDefault = 'assets/logo.png';

  /// Crest matching [languageCode] (`en` / `fr`).
  static String logoForLanguage(String languageCode) {
    return languageCode.toLowerCase() == 'fr' ? logoFr : logoEn;
  }

  /// Crest for the current [MaterialApp] / app locale.
  static String logoOf(BuildContext context) {
    return logoForLanguage(Localizations.localeOf(context).languageCode);
  }
}
