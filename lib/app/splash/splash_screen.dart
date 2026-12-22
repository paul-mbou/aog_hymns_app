import 'dart:async';

import 'package:aog_hymns_app/app/access/app_access_host.dart';
import 'package:aog_hymns_app/app/lyric/lyric_controller.dart';
import 'package:aog_hymns_app/app/lyric/lyric_repository.dart';
import 'package:aog_hymns_app/app/splash/splash_completion.dart';
import 'package:aog_hymns_app/core/bootstrap/app_bootstrap.dart';
import 'package:aog_hymns_app/core/shared/widgets/app_progress_indicator.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/core/theme/app_theme_colors.dart';
import 'package:aog_hymns_app/core/theme/brand_assets.dart';
import 'package:aog_hymns_app/core/utils/image_decode.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  /// Stay at least this long so the logo animation can finish on warm starts.
  static const _minVisible = Duration(milliseconds: 1400);

  late final AnimationController _entranceController;
  late final AnimationController _breathController;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scaleIn;
  late final Animation<double> _riseIn;
  late final Animation<double> _breath;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    splashCompleted.value = false;

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeIn = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _scaleIn = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _riseIn = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    _breath = Tween<double>(begin: 1.0, end: 1.035).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    _entranceController.forward().whenComplete(() {
      if (mounted) _breathController.repeat(reverse: true);
    });

    unawaited(_prepareThenGo());
  }

  Future<void> _prepareThenGo() async {
    final started = DateTime.now();
    try {
      await Future.wait<void>([
        AppBootstrap.completeDeferred(),
        _warmCatalog(),
      ]);
    } catch (e, st) {
      debugPrint('Splash prep failed (continuing): $e\n$st');
    }
    final remaining = _minVisible - DateTime.now().difference(started);
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (!mounted || _navigated) return;
    _goToApp();
  }

  /// Preload the bundled offline catalog while the splash animation runs.
  Future<void> _warmCatalog() async {
    try {
      final repo = ref.read(lyricRepositoryProvider);
      await repo.hasLocalCatalog();
      if (!mounted) return;
      ref.invalidate(englishHymnProvider);
      ref.invalidate(frenchHymnProvider);
      await Future.wait([
        ref.read(englishHymnProvider.future),
        ref.read(frenchHymnProvider.future),
      ]);
    } catch (_) {}
  }

  void _goToApp() {
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const AppAccessHost(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );
    // After the replacement frame so overlays land on AppAccessHost, not splash.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      splashCompleted.value = true;
    });
  }

  @override
  void dispose() {
    _breathController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final logoSize = size.shortestSide * 0.42;

    return Scaffold(
      backgroundColor: AppThemeColors.lightScaffold,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFCF8),
                  AppThemeColors.lightScaffold,
                  Color(0xFFF6EFE6),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
            child: SizedBox.expand(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _entranceController,
                  _breathController,
                ]),
                builder: (context, _) {
                  final logoScale = _scaleIn.value * _breath.value;
                  return Column(
                    children: [
                      const Spacer(flex: 3),
                      Opacity(
                        opacity: _fadeIn.value,
                        child: Transform.translate(
                          offset: Offset(0, _riseIn.value),
                          child: Transform.scale(
                            scale: logoScale,
                            child: SizedBox(
                              width: logoSize * 1.35,
                              height: logoSize * 1.35,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Soft brand halo behind the flame logo.
                                  Container(
                                    width: logoSize * 1.15,
                                    height: logoSize * 1.15,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          AppThemeColors.lightSeed.withValues(
                                            alpha: 0.16 * _fadeIn.value,
                                          ),
                                          AppThemeColors.lightSeed.withValues(
                                            alpha: 0.04 * _fadeIn.value,
                                          ),
                                          Colors.transparent,
                                        ],
                                        stops: const [0.0, 0.45, 1.0],
                                      ),
                                    ),
                                  ),
                                  Image.asset(
                                    BrandAssets.logoOf(context),
                                    width: logoSize,
                                    height: logoSize,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.medium,
                                    cacheWidth: imageCachePx(context, logoSize),
                                    cacheHeight: imageCachePx(
                                      context,
                                      logoSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Opacity(
                        opacity: _fadeIn.value,
                        child: Transform.translate(
                          offset: Offset(0, _riseIn.value * 0.6),
                          child: Column(
                            children: [
                              Text(
                                l10n.appTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: AppFonts.fraunces,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                  color: const Color(0xFF2A221C),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.appBrandTagline,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.6,
                                  color: AppThemeColors.lightSeed.withValues(
                                    alpha: 0.9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Opacity(
                        opacity: (_fadeIn.value * 1.15).clamp(0.0, 1.0),
                        child: AppProgressIndicator(
                          size: 30,
                          strokeWidth: 2.8,
                          color: AppThemeColors.lightSeed.withValues(
                            alpha: 0.85,
                          ),
                          trackColor: AppThemeColors.lightSeed.withValues(
                            alpha: 0.14,
                          ),
                        ),
                      ),
                      const Spacer(flex: 4),
                      Opacity(
                        opacity: _fadeIn.value,
                        child: Text(
                          l10n.splashOrganizationName,
                          style: TextStyle(
                            fontFamily: AppFonts.fraunces,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5C534C),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
