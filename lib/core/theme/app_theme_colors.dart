import 'package:material_ui/material_ui.dart';

/// Gold crest palette for AG Hymns.
///
/// Same ThemeData structure as FGM Hymnals; only the seed / surfaces differ.
abstract final class AppThemeColors {
  /// Seed for [ColorScheme.fromSeed] in light mode (antique gold).
  static const Color lightSeed = Color(0xFF8C6A12);

  /// Seed for [ColorScheme.fromSeed] in dark mode (bright gold).
  static const Color darkSeed = Color(0xFFE6C15A);

  /// Warm ivory parchment background (light).
  static const Color lightScaffold = Color(0xFFFFF8E8);

  /// Warm near-black background (dark).
  static const Color darkScaffold = Color(0xFF14110C);

  /// Soft control track used by inputs, chips, and segmented controls (light).
  static const Color lightTrack = Color(0x66F0E4C8);

  /// Soft control track for dark mode.
  static Color darkTrack(ColorScheme scheme) =>
      scheme.onSurface.withValues(alpha: 0.045);

  static ColorScheme lightScheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: lightSeed,
      brightness: Brightness.light,
    );
    return scheme.copyWith(
      surface: lightScaffold,
      primary: lightSeed,
      onPrimary: const Color(0xFF1A1408),
      secondaryContainer: lightSeed.withValues(alpha: 0.12),
      onSecondaryContainer: lightSeed,
      surfaceContainerHighest: lightTrack,
    );
  }

  static ColorScheme darkScheme() {
    const primary = Color(0xFFE6C15A);
    final scheme = ColorScheme.fromSeed(
      seedColor: darkSeed,
      brightness: Brightness.dark,
    );
    return scheme.copyWith(
      surface: darkScaffold,
      primary: primary,
      onPrimary: const Color(0xFF1A1408),
      secondaryContainer: primary.withValues(alpha: 0.22),
      onSecondaryContainer: primary,
    );
  }
}
