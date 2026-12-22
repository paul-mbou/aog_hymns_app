/// ISO 3166-1 alpha-2 countries that get the direct APK / MoMo path.
///
/// Temporarily limited to Cameroon — Payunit/MoMo checkout is CM-only for now.
/// Re-expand to full CEMAC + NG when payment supports those markets.
const Set<String> momoDistributionCountries = {'CM'};

bool isMomoDistributionCountry(String? countryCode) {
  if (countryCode == null || countryCode.isEmpty) return false;
  return momoDistributionCountries.contains(countryCode.toUpperCase());
}

/// Best-effort country from a locale tag like `fr_CM` or `en-NG`.
String? countryFromLocaleName(String localeName) {
  final normalized = localeName.replaceAll('-', '_');
  final parts = normalized.split('_');
  if (parts.length < 2) return null;
  final country = parts.last.toUpperCase();
  if (country.length != 2) return null;
  if (!RegExp(r'^[A-Z]{2}$').hasMatch(country)) return null;
  return country;
}
