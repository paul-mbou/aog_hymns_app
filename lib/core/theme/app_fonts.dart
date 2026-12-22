import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Preloads every Google Font used in the app so first paint never waits on
/// a network/cache fetch (UI, hymn body options, and display accents).
abstract final class AppFonts {
  /// Cached family names — avoid calling `GoogleFonts.*()` on list hot paths.
  static final String? ibmPlexSans = GoogleFonts.ibmPlexSans().fontFamily;
  static final String? fraunces = GoogleFonts.fraunces().fontFamily;

  /// App-wide UI text themes (IBM Plex Sans). Fraunces is applied explicitly
  /// where needed (hymn titles, verse/chorus body, number badges).
  static ({TextTheme light, TextTheme dark, String? fontFamily})
  uiTextThemes() {
    try {
      return (
        light: _ibmPlexSans(ThemeData.light().textTheme),
        dark: _ibmPlexSans(ThemeData.dark().textTheme),
        fontFamily: ibmPlexSans,
      );
    } catch (_) {
      return (
        light: ThemeData.light().textTheme,
        dark: ThemeData.dark().textTheme,
        fontFamily: null,
      );
    }
  }

  /// google_fonts 9 returns `material_ui`'s `TextTheme`, which is not the
  /// `TextTheme` that Flutter's `ThemeData` accepts, so map styles one by one.
  static TextTheme _ibmPlexSans(TextTheme base) {
    TextStyle? apply(TextStyle? style) =>
        style == null ? null : GoogleFonts.ibmPlexSans(textStyle: style);
    return base.copyWith(
      displayLarge: apply(base.displayLarge),
      displayMedium: apply(base.displayMedium),
      displaySmall: apply(base.displaySmall),
      headlineLarge: apply(base.headlineLarge),
      headlineMedium: apply(base.headlineMedium),
      headlineSmall: apply(base.headlineSmall),
      titleLarge: apply(base.titleLarge),
      titleMedium: apply(base.titleMedium),
      titleSmall: apply(base.titleSmall),
      bodyLarge: apply(base.bodyLarge),
      bodyMedium: apply(base.bodyMedium),
      bodySmall: apply(base.bodySmall),
      labelLarge: apply(base.labelLarge),
      labelMedium: apply(base.labelMedium),
      labelSmall: apply(base.labelSmall),
    );
  }

  /// google_fonts downloads without a timeout: on 2G a first launch could
  /// keep the splash up indefinitely. Past this, fonts finish loading lazily.
  static const _preloadTimeout = Duration(seconds: 3);

  /// Preload the default UI + lyric families. Optional hymn fonts (settings)
  /// load on demand when selected.
  static Future<void> preload() async {
    try {
      // Touch styles so google_fonts queues downloads / asset resolution.
      final styles = <TextStyle>[
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w400),
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w500),
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w600),
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w700),
        GoogleFonts.fraunces(fontWeight: FontWeight.w400),
        GoogleFonts.fraunces(fontWeight: FontWeight.w600),
        GoogleFonts.fraunces(fontWeight: FontWeight.w700),
      ];

      await GoogleFonts.pendingFonts(styles)
          .timeout(_preloadTimeout, onTimeout: () => const []);
    } catch (e, st) {
      // Never block launch if fonts fail (offline / first install edge cases).
      debugPrint('AppFonts.preload failed: $e\n$st');
    }
  }
}
