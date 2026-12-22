import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:aog_hymns_app/app/access/soft_migrate_banner.dart';
import 'package:aog_hymns_app/app/access/trial_reminder_banner.dart';
import 'package:aog_hymns_app/app/favorite/favorite_screen.dart';
import 'package:aog_hymns_app/app/locale/locale_provider.dart';
import 'package:aog_hymns_app/app/lyric/lyric_controller.dart';
import 'package:aog_hymns_app/app/lyric/lyric_repository.dart';
import 'package:aog_hymns_app/app/lyric/pull_to_refresh_coach.dart';
import 'package:aog_hymns_app/app/settings/settings_screen.dart';
import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_launch.dart';
import 'package:aog_hymns_app/core/shared/widgets/app_nav_scope.dart';
import 'package:aog_hymns_app/core/shared/widgets/drawer_menu_button.dart';
import 'package:aog_hymns_app/core/shared/widgets/language_toggle.dart';
import 'package:aog_hymns_app/core/shared/widgets/lyric_tile.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/core/theme/brand_assets.dart';
import 'package:aog_hymns_app/core/utils/hymn_search.dart';
import 'package:aog_hymns_app/core/utils/image_decode.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_gutter/flutter_gutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Bottom inset so list content clears the scroll-to-top FAB.
const double _kFloatingNavClearance = 24;

/// Brand block above the pinned search row (padding + menu button height).
const double _kBrandHeaderPadTop = 12;
const double _kBrandHeaderPadBottom = 4;
const double _kBrandHeaderContentHeight = 48;
const double _kBrandHeaderExtent =
    _kBrandHeaderPadTop + _kBrandHeaderContentHeight + _kBrandHeaderPadBottom;

/// Shared height for the list search field + language toggle row.
const double _kSearchRowHeight = 48;
const double _kSearchRowHeightCollapsed = 36;
const double _kSearchHeaderExpandedPadTop = 8;
const double _kSearchHeaderExpandedPadBottom = 8;
const double _kSearchHeaderCollapsedPadTop = 4;
const double _kSearchHeaderCollapsedPadBottom = 6;
const double _kSearchHeaderMaxExtent =
    _kSearchHeaderExpandedPadTop +
    _kSearchRowHeight +
    _kSearchHeaderExpandedPadBottom;
const double _kSearchHeaderMinExtent =
    _kSearchHeaderCollapsedPadTop +
    _kSearchRowHeightCollapsed +
    _kSearchHeaderCollapsedPadBottom;

/// Offset where the brand is gone and search is fully minified — first
/// results sit just under the pinned bar.
const double _kSearchResultsRevealOffset =
    _kBrandHeaderExtent + (_kSearchHeaderMaxExtent - _kSearchHeaderMinExtent);

class LyricListScreen extends ConsumerStatefulWidget {
  const LyricListScreen({super.key});

  @override
  ConsumerState<LyricListScreen> createState() => _LyricListScreenState();
}

class _LyricListScreenState extends ConsumerState<LyricListScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    NotificationLaunch.instance.revision.addListener(_showHymnListTab);
  }

  @override
  void dispose() {
    NotificationLaunch.instance.revision.removeListener(_showHymnListTab);
    super.dispose();
  }

  void _showHymnListTab() {
    if (mounted) setState(() => _tabIndex = 0);
  }

  void _onDestinationSelected(int index) {
    setState(() => _tabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AppNavScope(
      selectedIndex: _tabIndex,
      onSelect: _onDestinationSelected,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: const [
                  _HymnHomeTab(),
                  FavoriteScreen(chromeVisible: true),
                  SettingsScreen(chromeVisible: true),
                ],
              ),
            ),
            const SoftMigrateBanner(),
            const TrialReminderBanner(),
          ],
        ),
      ),
    );
  }
}

class _HymnHomeTab extends ConsumerStatefulWidget {
  const _HymnHomeTab();

  @override
  ConsumerState<_HymnHomeTab> createState() => _HymnHomeTabState();
}

class _HymnHomeTabState extends ConsumerState<_HymnHomeTab> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _scrollController = ScrollController();
  final _showScrollToTop = ValueNotifier(false);
  String _query = '';
  Timer? _searchDebounce;
  Timer? _coachDelay;
  bool _coachAttempted = false;
  bool _coachPlaying = false;
  bool _showPullHint = false;
  bool _isRetrying = false;

  static const double _scrollToTopThreshold = 280;
  static const _searchDebounceDuration = Duration(milliseconds: 250);
  static const _coachStartDelay = Duration(milliseconds: 1400);
  static const double _coachPullOffset = 56;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollPositionChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _coachDelay?.cancel();
    _scrollController.removeListener(_onScrollPositionChanged);
    _scrollController.dispose();
    _showScrollToTop.dispose();
    _searchFocusNode.unfocus();
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScrollPositionChanged() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final show = offset >= _scrollToTopThreshold;
    if (show != _showScrollToTop.value) {
      _showScrollToTop.value = show;
    }
    // User took over — stop coaching so we don't fight their gesture.
    if (_coachPlaying && offset > 8) {
      _cancelPullCoach(hideHint: true);
    }
  }

  void _schedulePullCoachIfNeeded({required bool hasHymns}) {
    if (_coachAttempted || !hasHymns) return;
    _coachAttempted = true;
    _coachDelay?.cancel();
    _coachDelay = Timer(_coachStartDelay, () {
      unawaited(_maybePlayPullCoach());
    });
  }

  Future<void> _maybePlayPullCoach() async {
    if (!mounted || _coachPlaying) return;
    if (AppNavScope.of(context).selectedIndex != 0) return;
    if (!(await PullToRefreshCoach.shouldShow())) return;
    if (!mounted) return;
    if (AppNavScope.of(context).selectedIndex != 0) return;
    if (!_scrollController.hasClients) return;
    // Only coach when the list is at the top (ready to pull).
    if (_scrollController.offset > 4) return;

    await PullToRefreshCoach.markShown();
    if (!mounted) return;

    setState(() {
      _coachPlaying = true;
      _showPullHint = true;
    });

    try {
      for (var i = 0; i < 2; i++) {
        if (!mounted || !_coachPlaying) return;
        if (AppNavScope.of(context).selectedIndex != 0) {
          _cancelPullCoach(hideHint: true);
          return;
        }
        if (!_scrollController.hasClients) return;
        await _scrollController.animateTo(
          -_coachPullOffset,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
        );
        if (!mounted || !_coachPlaying) return;
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeInOutCubic,
        );
        if (i == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 180));
        }
      }
    } catch (_) {
      // Scroll may be disposed mid-animation.
    } finally {
      if (mounted) {
        setState(() {
          _coachPlaying = false;
          _showPullHint = false;
        });
      }
    }
  }

  void _cancelPullCoach({required bool hideHint}) {
    _coachDelay?.cancel();
    _coachDelay = null;
    if (!_coachPlaying && !_showPullHint) return;
    setState(() {
      _coachPlaying = false;
      if (hideHint) _showPullHint = false;
    });
    if (_scrollController.hasClients && _scrollController.offset < 0) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    if (_query.isEmpty && _searchController.text.isEmpty) {
      _searchFocusNode.unfocus();
      return;
    }
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() => _query = '');
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.trim().isEmpty) {
      if (_query.isNotEmpty) setState(() => _query = '');
      return;
    }
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      if (value == _query) return;
      setState(() => _query = value);
      // Wait one frame so the filtered list lays out, then reveal results.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _revealSearchResultsUnderPinnedBar();
      });
    });
  }

  /// Soft-scrolls so the top search hits sit under the minified pinned bar.
  /// No-op when already at/above that reveal offset.
  void _revealSearchResultsUnderPinnedBar() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final target = _kSearchResultsRevealOffset.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final current = position.pixels;
    if (current <= target + 1) return;

    final distance = current - target;
    final ms = (260 + distance * 0.22).clamp(260, 680).round();
    _scrollController.animateTo(
      target,
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _scrollToTop() async {
    if (!_scrollController.hasClients || _scrollController.offset <= 0) {
      return;
    }
    final offset = _scrollController.offset;
    // Longer when farther down so the glide stays gentle, never abrupt.
    final ms = (520 + offset * 0.42).clamp(560, 1400).round();
    await _scrollController.animateTo(
      0,
      duration: Duration(milliseconds: ms),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _retryLoadHymns() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    final languageIsEnglish =
        ref.read(deviceLocaleProvider) == LanguageEnum.en.name;
    final provider = languageIsEnglish
        ? englishHymnProvider
        : frenchHymnProvider;
    try {
      ref.invalidate(provider);
      await ref.read(provider.future);
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  Future<void> _pullToRefresh() async {
    _cancelPullCoach(hideHint: true);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref.read(lyricRepositoryProvider).refreshCatalog();
      ref.invalidate(englishHymnProvider);
      ref.invalidate(frenchHymnProvider);
      await Future.wait([
        ref.read(englishHymnProvider.future),
        ref.read(frenchHymnProvider.future),
      ]);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.hymnsUpdatedSuccess),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.couldNotReachServer),
        ),
      );
    }
  }

  ({String q, bool en, List<Lyric> english, List<Lyric> french})? _searchKey;
  List<Lyric> _searchResults = const [];

  /// Called from [build]; results are memoized so unrelated rebuilds
  /// (theme, scroll, banners) don't rerun the cross-language search.
  List<Lyric> _filtered(List<Lyric> lyrics, {required bool languageIsEnglish}) {
    final q = _query.trim();
    if (q.isEmpty) return lyrics;

    final english = ref.watch(englishHymnProvider).value ?? const <Lyric>[];
    final french = ref.watch(frenchHymnProvider).value ?? const <Lyric>[];
    final key = _searchKey;
    if (key != null &&
        key.q == q &&
        key.en == languageIsEnglish &&
        identical(key.english, english) &&
        identical(key.french, french)) {
      return _searchResults;
    }
    _searchKey = (
      q: q,
      en: languageIsEnglish,
      english: english,
      french: french,
    );
    return _searchResults = searchHymns(
      query: q,
      english: english,
      french: french,
      preferredLanguageIsEnglish: languageIsEnglish,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final languageIsEnglish =
        ref.watch(deviceLocaleProvider) == LanguageEnum.en.name;
    final asyncLyrics = languageIsEnglish
        ? ref.watch(englishHymnProvider)
        : ref.watch(frenchHymnProvider);

    final bg = scheme.surface;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final hasHymns = asyncLyrics.maybeWhen(
      data: (lyrics) => lyrics.isNotEmpty,
      orElse: () => false,
    );
    if (hasHymns && !_coachAttempted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _schedulePullCoachIfNeeded(hasHymns: true);
      });
    }

    return ColoredBox(
      color: bg,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            RefreshIndicator(
              onRefresh: _pullToRefresh,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // Brand scrolls away; search + language stay pinned and minify.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        _kBrandHeaderPadTop,
                        20,
                        _kBrandHeaderPadBottom,
                      ),
                      child: SizedBox(
                        height: _kBrandHeaderContentHeight,
                        child: _BrandHeader(l10n: l10n),
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SearchBarHeaderDelegate(
                      backgroundColor: bg,
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      hint: l10n.searchHint,
                      onChanged: _onSearchChanged,
                      languageIsEnglish: languageIsEnglish,
                      frenchLabel: l10n.languageFrench,
                      englishLabel: l10n.languageEnglish,
                      onSelectFrench: () => ref
                          .read(deviceLocaleProvider.notifier)
                          .setLocale(LanguageEnum.fr),
                      onSelectEnglish: () => ref
                          .read(deviceLocaleProvider.notifier)
                          .setLocale(LanguageEnum.en),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.allHymnsOffline,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: scheme.onSurface.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...(_isRetrying
                      ? const [_HymnListLoadingSliver()]
                      : asyncLyrics.when(
                          data: (lyrics) {
                            final items = _filtered(
                              lyrics,
                              languageIsEnglish: languageIsEnglish,
                            );
                            if (items.isEmpty) {
                              return [
                                _HymnListMessageSliver(
                                  message: _query.trim().isEmpty
                                      ? l10n.couldNotLoadHymns
                                      : l10n.noSearchResults,
                                ),
                              ];
                            }
                            return [
                              _HymnListResultsSliver(
                                items: items,
                                onOpen: _clearSearch,
                              ),
                            ];
                          },
                          loading: () => const [_HymnListLoadingSliver()],
                          error: (_, _) => [
                            _HymnListErrorSliver(
                              message: l10n.couldNotLoadHymns,
                              retryLabel: l10n.retry,
                              onRetry: _retryLoadHymns,
                            ),
                          ],
                        )),
                ],
              ),
            ),
            if (_showPullHint)
              Positioned(
                top: _kBrandHeaderExtent + _kSearchHeaderMinExtent + 8,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: _PullToRefreshHintChip(label: l10n.pullToRefreshHint),
                ),
              ),
            Positioned(
              right: 16,
              bottom: _kFloatingNavClearance + bottomInset + 8,
              child: ValueListenableBuilder<bool>(
                valueListenable: _showScrollToTop,
                builder: (context, show, _) {
                  return IgnorePointer(
                    ignoring: !show,
                    child: AnimatedScale(
                      scale: show ? 1 : 0.85,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: AnimatedOpacity(
                        opacity: show ? 1 : 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: FloatingActionButton.small(
                          heroTag: 'hymn_scroll_to_top',
                          tooltip: l10n.scrollToTop,
                          onPressed: _scrollToTop,
                          child: const Icon(LucideIcons.arrowUp, size: 20),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        const DrawerMenuButton(),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                BrandAssets.logoOf(context),
                width: 36,
                height: 36,
                opacity: const AlwaysStoppedAnimation(0.72),
                cacheWidth: imageCachePx(context, 36),
                cacheHeight: imageCachePx(context, 36),
                filterQuality: FilterQuality.medium,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTitle.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.fraunces,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.appBrandTagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

/// Brief bilingual tip shown with the pull-to-refresh coaching bounce.
class _PullToRefreshHintChip extends StatefulWidget {
  const _PullToRefreshHintChip({required this.label});

  final String label;

  @override
  State<_PullToRefreshHintChip> createState() => _PullToRefreshHintChipState();
}

class _PullToRefreshHintChipState extends State<_PullToRefreshHintChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _bob;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    _bob = Tween<double>(
      begin: 0,
      end: 8,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fade.drive(Tween(begin: 0.85, end: 1)),
      child: AnimatedBuilder(
        animation: _bob,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _bob.value),
            child: child,
          );
        },
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isDark
                  ? scheme.surfaceContainerHighest.withValues(alpha: 0.94)
                  : scheme.surface.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.primary.withValues(alpha: isDark ? 0.28 : 0.16),
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.arrowDown, size: 16, color: scheme.primary),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pinned search + language row that shrinks while the hymn list scrolls.
class _SearchBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SearchBarHeaderDelegate({
    required this.backgroundColor,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    required this.languageIsEnglish,
    required this.frenchLabel,
    required this.englishLabel,
    required this.onSelectFrench,
    required this.onSelectEnglish,
  });

  final Color backgroundColor;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool languageIsEnglish;
  final String frenchLabel;
  final String englishLabel;
  final VoidCallback onSelectFrench;
  final VoidCallback onSelectEnglish;

  @override
  double get maxExtent => _kSearchHeaderMaxExtent;

  @override
  double get minExtent => _kSearchHeaderMinExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(0.001, double.infinity);
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final padTop = lerpDouble(
      _kSearchHeaderExpandedPadTop,
      _kSearchHeaderCollapsedPadTop,
      t,
    )!;
    final padBottom = lerpDouble(
      _kSearchHeaderExpandedPadBottom,
      _kSearchHeaderCollapsedPadBottom,
      t,
    )!;
    final scheme = Theme.of(context).colorScheme;
    final showDivider = overlapsContent || t > 0.35;
    final extent = maxExtent - shrinkOffset.clamp(0.0, maxExtent - minExtent);
    final rowHeight = (extent - padTop - padBottom).clamp(
      _kSearchRowHeightCollapsed,
      _kSearchRowHeight,
    );

    return SizedBox(
      height: extent,
      child: Material(
        color: backgroundColor,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border(
              bottom: BorderSide(
                color: scheme.primary.withValues(alpha: showDivider ? 0.12 : 0),
              ),
            ),
            boxShadow: showDivider
                ? [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, padTop, 20, padBottom),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SizedBox(
                    height: rowHeight,
                    child: _SearchField(
                      controller: controller,
                      focusNode: focusNode,
                      hint: hint,
                      onChanged: onChanged,
                      height: rowHeight,
                      compact: t > 0.55,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                LanguageToggle(
                  subtle: true,
                  height: rowHeight,
                  isEnglish: languageIsEnglish,
                  frenchLabel: frenchLabel,
                  englishLabel: englishLabel,
                  onSelectFrench: onSelectFrench,
                  onSelectEnglish: onSelectEnglish,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SearchBarHeaderDelegate oldDelegate) {
    return backgroundColor != oldDelegate.backgroundColor ||
        hint != oldDelegate.hint ||
        languageIsEnglish != oldDelegate.languageIsEnglish ||
        frenchLabel != oldDelegate.frenchLabel ||
        englishLabel != oldDelegate.englishLabel ||
        controller != oldDelegate.controller ||
        focusNode != oldDelegate.focusNode;
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    this.height = _kSearchRowHeight,
    this.compact = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final double height;
  final bool compact;

  void _clear() {
    controller.clear();
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final iconSize = compact ? 17.0 : 20.0;
    final fontSize = compact ? 13.0 : 14.5;
    final horizontalPad = compact ? 10.0 : 14.0;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;
        return TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            height: 1.2,
            color: scheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: 0,
            ),
            prefixIconConstraints: BoxConstraints(
              minWidth: compact ? 36 : 42,
              minHeight: height,
            ),
            suffixIconConstraints: BoxConstraints(
              minWidth: compact ? 34 : 40,
              minHeight: height,
            ),
            prefixIcon: Icon(
              LucideIcons.search,
              size: iconSize,
              color: scheme.onSurface.withValues(alpha: 0.34),
            ),
            suffixIcon: hasText
                ? IconButton(
                    tooltip: l10n.clear,
                    onPressed: _clear,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: compact ? 34 : 40,
                      minHeight: height,
                    ),
                    icon: Icon(
                      LucideIcons.x,
                      size: compact ? 16 : 18,
                      color: scheme.onSurface.withValues(alpha: 0.4),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}

class _HymnListLoadingSliver extends StatelessWidget {
  const _HymnListLoadingSliver();

  static const int _itemCount = 8;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, _kFloatingNavClearance),
      sliver: SliverList.separated(
        itemCount: _itemCount,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: scheme.primary.withValues(alpha: 0.10)),
        itemBuilder: (context, index) => const _LyricTileSkeleton(),
      ),
    );
  }
}

/// Placeholder that mirrors [LyricTile] while hymns are loading.
class _LyricTileSkeleton extends StatefulWidget {
  const _LyricTileSkeleton();

  @override
  State<_LyricTileSkeleton> createState() => _LyricTileSkeletonState();
}

class _LyricTileSkeletonState extends State<_LyricTileSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark
        ? scheme.onSurface.withValues(alpha: 0.10)
        : scheme.onSurface.withValues(alpha: 0.07);
    final highlight = isDark
        ? scheme.onSurface.withValues(alpha: 0.18)
        : scheme.onSurface.withValues(alpha: 0.12);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final color = Color.lerp(base, highlight, _pulse.value)!;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBar(
                      width: double.infinity,
                      height: 16,
                      color: color,
                    ),
                    const SizedBox(height: 8),
                    _SkeletonBar(width: 140, height: 11, color: color),
                    const SizedBox(height: 6),
                    _SkeletonBar(width: 96, height: 11, color: color),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _HymnListMessageSliver extends StatelessWidget {
  const _HymnListMessageSliver({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.5)),
          ),
        ),
      ),
    );
  }
}

class _HymnListErrorSliver extends StatelessWidget {
  const _HymnListErrorSliver({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.cloudOff, size: 48, color: Colors.grey.shade600),
              const Gutter(),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Gutter(),
              FilledButton.icon(
                onPressed: () => unawaited(onRetry()),
                icon: const Icon(LucideIcons.refreshCw),
                label: Text(retryLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HymnListResultsSliver extends StatelessWidget {
  const _HymnListResultsSliver({required this.items, required this.onOpen});

  final List<Lyric> items;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, _kFloatingNavClearance),
      sliver: SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: scheme.primary.withValues(alpha: 0.10)),
        itemBuilder: (context, index) {
          final lyric = items[index];
          return LyricTile(lyric: lyric, onOpen: onOpen);
        },
      ),
    );
  }
}
