import 'package:aog_hymns_app/core/distribution/app_shell.dart';
import 'package:aog_hymns_app/app/locale/locale_provider.dart';
import 'package:aog_hymns_app/app/locale/theme_provider.dart';
import 'package:aog_hymns_app/app/splash/splash_screen.dart';
import 'package:aog_hymns_app/core/navigation/root_navigator.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/core/theme/app_theme.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root [MaterialApp]: locale, theme, and entry navigation.
class HymnApp extends ConsumerWidget {
  const HymnApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final fonts = AppFonts.uiTextThemes();
    final wrapShell = ref.watch(appShellBuilderProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      locale: Locale(ref.watch(deviceLocaleProvider)),
      supportedLocales: AppLocalizations.supportedLocales,
      // Prefer material_ui delegates here so gen-l10n regenerations that
      // reintroduce flutter_localizations Global* imports cannot break the app.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.light(
        textTheme: fonts.light,
        fontFamily: fonts.fontFamily,
      ),
      darkTheme: AppTheme.dark(
        textTheme: fonts.dark,
        fontFamily: fonts.fontFamily,
      ),
      themeMode: themeMode,
      navigatorKey: rootNavigatorKey,
      // Keep flavor shells above the navigator so splash pushReplacement does
      // not dispose upgrade / uninstall prompts mid-dialog.
      builder: (context, child) => wrapShell(child ?? const SizedBox.shrink()),
      home: const SplashScreen(),
    );
  }
}
