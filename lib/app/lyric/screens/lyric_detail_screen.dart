import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:aog_hymns_app/app/favorite/favorite_controller.dart';
import 'package:aog_hymns_app/app/harmonyforge/harmonyforge_media_service.dart';
import 'package:aog_hymns_app/app/locale/locale_provider.dart';
import 'package:aog_hymns_app/app/lyric/lyric_controller.dart';
import 'package:aog_hymns_app/app/lyric/screens/widgets/projection_view.dart';
import 'package:aog_hymns_app/app/settings/support_actions.dart';
import 'package:aog_hymns_app/app/settings/typography_settings_provider.dart';
import 'package:aog_hymns_app/core/config/feature_flags.dart';
import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:aog_hymns_app/core/theme/brand_assets.dart';
import 'package:aog_hymns_app/core/shared/widgets/app_progress_indicator.dart';
import 'package:aog_hymns_app/core/shared/widgets/language_toggle.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/core/theme/app_theme_colors.dart';
import 'package:aog_hymns_app/core/utils/image_decode.dart';
import 'package:aog_hymns_app/core/utils/string_extension.dart';
import 'package:aog_hymns_app/core/widgets/hymn_text_display.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_file/open_file.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pdfx_lite/pdfx_lite.dart';

/// Human-readable message for each [MediaDownloadFailure].
String _failureMessage(AppLocalizations l10n, MediaDownloadFailure failure) =>
    switch (failure) {
      MediaDownloadFailure.noUrl => l10n.errorNoFileForHymn,
      MediaDownloadFailure.invalidUrl => l10n.errorInvalidDownloadLink,
      MediaDownloadFailure.noInternet => l10n.errorNoInternet,
      MediaDownloadFailure.forbidden => l10n.errorDownloadForbidden,
      MediaDownloadFailure.notFound => l10n.errorFileNotFound,
      MediaDownloadFailure.serverError => l10n.errorDownloadFailed,
    };

class LyricDetailScreen extends ConsumerStatefulWidget {
  final Lyric lyric;
  const LyricDetailScreen({super.key, required this.lyric});

  @override
  ConsumerState<LyricDetailScreen> createState() => _LyricDetailScreenState();
}

class _LyricDetailScreenState extends ConsumerState<LyricDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late final PageController _tabPageController;
  final _audioPlayer = AudioPlayer();
  int _selectedTabIndex = 0;
  bool _audioFileAvailable = false;

  /// Hymn content currently shown (swaps when the language toggle succeeds).
  late Lyric _displayedLyric;

  /// Non-null once audio is available locally (downloaded or cached).
  String? _localAudioPath;

  /// Non-null once the partition PDF has been downloaded locally.
  String? _localPartitionPath;

  bool _audioDownloading = false;
  bool _partitionDownloading = false;

  final ValueNotifier<Duration> _audioPosition = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> _audioDuration = ValueNotifier(Duration.zero);
  bool _isSeeking = false;

  static const _kTabHeaderExtent = 48.0;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  String _getAssetAudioSource() => 'songs/${_displayedLyric.id}.mp3';

  Future<bool> _assetAudioExists() async {
    try {
      await DefaultAssetBundle.of(
        context,
      ).load('assets/${_getAssetAudioSource()}');
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _displayedLyric = widget.lyric;
    _tabPageController = PageController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _positionSub = _audioPlayer.onPositionChanged.listen((position) {
      if (!_isSeeking && mounted) {
        _audioPosition.value = position;
      }
    });
    _durationSub = _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) _audioDuration.value = duration;
    });
    _playerStateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      if (state == PlayerState.playing) {
        if (!_animationController.isCompleted) {
          _animationController.forward();
        }
      } else if (state == PlayerState.paused ||
          state == PlayerState.stopped ||
          state == PlayerState.completed) {
        if (_animationController.isCompleted) {
          _animationController.reverse();
        }
      }
      if (state == PlayerState.completed) {
        _audioPosition.value = Duration.zero;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkAudioAndPartitionAvailability();
    });
  }

  Future<void> _checkAudioAndPartitionAvailability() async {
    final media = ref.read(harmonyForgeMediaServiceProvider);
    final fromAssets = await _assetAudioExists();
    final localAudio = await media.getLocalAudioPath(
      _displayedLyric.songNumber,
      _displayedLyric.contentLanguage,
    );
    final localPartition = FeatureFlags.showSheetMusic
        ? await media.getLocalPartitionPath(
            _displayedLyric.songNumber,
            _displayedLyric.contentLanguage,
          )
        : null;
    if (!mounted) return;
    setState(() {
      _audioFileAvailable = fromAssets || localAudio != null;
      _localAudioPath = localAudio;
      _localPartitionPath = localPartition;
    });
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    _positionSub = null;
    _durationSub = null;
    _playerStateSub = null;
    _audioPosition.dispose();
    _audioDuration.dispose();
    _tabPageController.dispose();
    _animationController.stop();
    _animationController.dispose();
    // Stop playback before releasing the native player.
    unawaited(_audioPlayer.stop().catchError((_) {}));
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_selectedTabIndex == index) return;
    setState(() => _selectedTabIndex = index);
    if (!_tabPageController.hasClients) return;
    _tabPageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _onTabPageChanged(int index) {
    if (_selectedTabIndex == index) return;
    setState(() => _selectedTabIndex = index);
  }

  Future<void> _seekTo(Duration position) async {
    final maxMs = _audioDuration.value.inMilliseconds;
    if (maxMs <= 0) return;
    final clamped = Duration(
      milliseconds: position.inMilliseconds.clamp(0, maxMs),
    );
    await _audioPlayer.seek(clamped);
    if (mounted) _audioPosition.value = clamped;
  }

  Future<void> _seekRelative(Duration offset) async {
    await _seekTo(_audioPosition.value + offset);
  }

  /// Favorite key: id can be int (e.g. 1) or string (e.g. "160A").
  String get _favoriteIdKey => _displayedLyric.id.toString();

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
    );
  }

  Future<void> _reportHymnInconsistency() async {
    final l10n = AppLocalizations.of(context)!;
    var version = '';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version} (${info.buildNumber})';
    } catch (_) {}
    final number = _displayedLyric.songNumber.isNotEmpty
        ? _displayedLyric.songNumber
        : _displayedLyric.songId.toString();
    final title = _displayedLyric.songTitle.isNotEmpty
        ? _displayedLyric.songTitle
        : l10n.untitledHymn;
    final launched = await SupportActions.sendMail(
      subject: l10n.reportHymnEmailSubject(number),
      body: l10n.reportHymnEmailBody(number, title, version),
    );
    if (!launched && mounted) {
      _showSnackBar(l10n.reportHymnEmailFailed);
    }
  }

  Lyric? _findCounterpart(List<Lyric>? list, {required bool wantEnglish}) {
    if (list == null) return null;
    final id = _displayedLyric.id.toString();
    for (final lyric in list) {
      if (lyric.id.toString() != id) continue;
      if (wantEnglish ? lyric.availableInEn : lyric.availableInFr) {
        return lyric;
      }
    }
    return null;
  }

  Future<void> _applyDisplayedLyric(Lyric next) async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    if (_animationController.isCompleted) {
      _animationController.reset();
    }
    if (!mounted) return;
    setState(() {
      _displayedLyric = next;
      _audioFileAvailable = false;
      _localAudioPath = null;
      _localPartitionPath = null;
      _audioDownloading = false;
      _partitionDownloading = false;
    });
    _audioPosition.value = Duration.zero;
    _audioDuration.value = Duration.zero;
    await _checkAudioAndPartitionAvailability();
  }

  Future<void> _onSelectLanguage({required bool wantEnglish}) async {
    final currentlyEnglish = _displayedLyric.contentLanguage == 'en';
    if (wantEnglish == currentlyEnglish) return;

    final l10n = AppLocalizations.of(context)!;
    final otherList = wantEnglish
        ? ref.read(englishHymnProvider).value
        : ref.read(frenchHymnProvider).value;
    final counterpart = _findCounterpart(otherList, wantEnglish: wantEnglish);

    if (counterpart == null) {
      _showSnackBar(l10n.hymnNoTranslation);
      return;
    }

    await ref
        .read(deviceLocaleProvider.notifier)
        .setLocale(wantEnglish ? LanguageEnum.en : LanguageEnum.fr);
    await _applyDisplayedLyric(counterpart);
  }

  /// Plays from local if cached, downloads then plays if only a remote URL
  /// is available, or plays from a bundled asset.
  Future<void> _handleAudioPlayTap() async {
    if (_localAudioPath != null) {
      await _playOrPauseAudio();
    } else if (_displayedLyric.audioUrl.isNotEmpty) {
      await _downloadThenPlayAudio();
    } else if (_audioFileAvailable) {
      await _playOrPauseAudio();
    }
  }

  /// Plays or pauses from the already-resolved local / asset source.
  ///
  /// If the local file is corrupt (playback fails), it is deleted and
  /// the download flow is triggered automatically when a remote URL is set.
  Future<void> _playOrPauseAudio() async {
    if (_audioPlayer.state == PlayerState.playing) {
      await _audioPlayer.pause();
      return;
    }

    if (_audioPlayer.state == PlayerState.paused) {
      await _audioPlayer.resume();
      return;
    }

    try {
      final source = _localAudioPath != null
          ? DeviceFileSource(_localAudioPath!) as Source
          : AssetSource(_getAssetAudioSource());
      await _audioPlayer.play(source);
    } catch (e) {
      debugPrint('Error playing audio: $e');
      if (_localAudioPath != null) {
        await _deleteCorruptAudio();
        if (_displayedLyric.audioUrl.isNotEmpty) {
          if (mounted) {
            _showSnackBar(
              AppLocalizations.of(context)!.corruptFileRedownloading,
            );
          }
          await _downloadThenPlayAudio();
          return;
        }
      }
      if (mounted) {
        _showSnackBar(AppLocalizations.of(context)!.audioCouldNotPlay);
      }
    }
  }

  Future<void> _deleteCorruptAudio() async {
    try {
      final path = _localAudioPath;
      if (path != null) await File(path).delete();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _localAudioPath = null;
        _audioFileAvailable = false;
      });
    }
  }

  /// Downloads the audio file, caches it locally, then starts playback.
  Future<void> _downloadThenPlayAudio() async {
    setState(() => _audioDownloading = true);
    try {
      final path = await ref
          .read(harmonyForgeMediaServiceProvider)
          .downloadAudio(
            _displayedLyric.songNumber,
            _displayedLyric.audioUrl,
            _displayedLyric.contentLanguage,
          );
      if (!mounted) return;
      setState(() {
        _localAudioPath = path;
        _audioFileAvailable = true;
        _audioDownloading = false;
      });
      await _playOrPauseAudio();
    } on MediaDownloadException catch (e) {
      if (!mounted) return;
      setState(() => _audioDownloading = false);
      _showSnackBar(_failureMessage(AppLocalizations.of(context)!, e.failure));
    } catch (_) {
      if (!mounted) return;
      setState(() => _audioDownloading = false);
      _showSnackBar(AppLocalizations.of(context)!.downloadFailedGeneric);
    }
  }

  /// Downloads the partition and caches it locally for inline viewing.
  Future<void> _downloadThenOpenPartition() async {
    setState(() => _partitionDownloading = true);
    try {
      final path = await ref
          .read(harmonyForgeMediaServiceProvider)
          .downloadPartition(
            _displayedLyric.songNumber,
            _displayedLyric.partitionUrl,
            _displayedLyric.contentLanguage,
          );
      if (!mounted) return;
      setState(() {
        _localPartitionPath = path;
        _partitionDownloading = false;
      });
    } on MediaDownloadException catch (e) {
      if (!mounted) return;
      setState(() => _partitionDownloading = false);
      _showSnackBar(_failureMessage(AppLocalizations.of(context)!, e.failure));
    } catch (_) {
      if (!mounted) return;
      setState(() => _partitionDownloading = false);
      _showSnackBar(AppLocalizations.of(context)!.downloadFailedGeneric);
    }
  }

  /// Opens a locally cached partition in an external app (unsupported formats
  /// only — PDF and images use the in-app viewers).
  Future<void> _openPartitionExternally(String path) async {
    if (_isImagePartitionPath(path) || _isPdfPartitionPath(path)) return;
    final result = await OpenFile.open(path);
    if (result.type != ResultType.done && mounted) {
      _showSnackBar(
        AppLocalizations.of(context)!.couldNotOpenFile(result.message),
      );
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      await ref
          .read(favoriteNotifierProvider.notifier)
          .toggleFavorite(_displayedLyric.id);
    } catch (e) {
      debugPrint('Error toggling favorite: ${e.toString()}');
    } finally {
      ref.invalidate(isFavoriteProvider(_favoriteIdKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFavorite = ref.watch(isFavoriteProvider(_favoriteIdKey));

    ref.listen<String>(deviceLocaleProvider, (previous, next) {
      final wantEnglish = next == LanguageEnum.en.name;
      final currentlyEnglish = _displayedLyric.contentLanguage == 'en';
      if (wantEnglish == currentlyEnglish) return;
      final otherList = wantEnglish
          ? ref.read(englishHymnProvider).value
          : ref.read(frenchHymnProvider).value;
      final counterpart = _findCounterpart(otherList, wantEnglish: wantEnglish);
      if (counterpart != null) {
        _applyDisplayedLyric(counterpart);
      }
    });

    final hasLocalAudio = _localAudioPath != null || _audioFileAvailable;
    final hasRemoteAudio = _displayedLyric.audioUrl.isNotEmpty;
    final showAudioBar =
        _selectedTabIndex == 0 && (hasLocalAudio || hasRemoteAudio);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // Mini player is the default height (expanded chrome no longer grows it).
    final audioBarBottomPadding = showAudioBar ? 92 + bottomInset : 32.0;

    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                elevation: 0,
                scrolledUnderElevation: 0,
                toolbarHeight: 70,
                titleSpacing: 0,
                leadingWidth: 64,
                leading: BackButton(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.72),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                actions: [
                  IconButton(
                    tooltip: l10n.reportHymnTooltip,
                    onPressed: _reportHymnInconsistency,
                    icon: Icon(
                      LucideIcons.flag,
                      size: 20,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.56),
                    ),
                  ),
                  IconButton(
                    tooltip: (isFavorite.value ?? false)
                        ? l10n.removeFromFavorites
                        : l10n.addToFavorites,
                    onPressed: () async {
                      await _toggleFavorite();
                    },
                    icon: Icon(
                      (isFavorite.value ?? false)
                          ? Icons.favorite_rounded
                          : LucideIcons.heart,
                      size: 22,
                      color: (isFavorite.value ?? false)
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.32),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      IgnorePointer(
                        child: Image.asset(
                          BrandAssets.logoOf(context),
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          opacity: const AlwaysStoppedAnimation(0.08),
                          cacheWidth: imageCachePx(context, 180),
                          cacheHeight: imageCachePx(context, 180),
                          filterQuality: FilterQuality.low,
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 72),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.detailBrandTitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    height: 1.15,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                ),
                               
                                const SizedBox(height: 2),
                                Text(
                                  l10n.detailBrandSubtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: AppFonts.fraunces,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabHeaderDelegate(
                  extent: _kTabHeaderExtent,
                  lyricsLabel: l10n.lyricsTab,
                  sheetMusicLabel: l10n.sheetMusicTab,
                  showSheetMusic: FeatureFlags.showSheetMusic,
                  projectionLabel: l10n.projectionTab,
                  songHistoryLabel: l10n.songHistoryTab,
                  selectedIndex: _selectedTabIndex,
                  onTabSelected: _onTabSelected,
                  isEnglish: _displayedLyric.contentLanguage == 'en',
                  frenchLabel: l10n.languageFrench,
                  englishLabel: l10n.languageEnglish,
                  onSelectFrench: () => _onSelectLanguage(wantEnglish: false),
                  onSelectEnglish: () => _onSelectLanguage(wantEnglish: true),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: true,
                child: _DetailTabBody(
                  pageController: _tabPageController,
                  onPageChanged: _onTabPageChanged,
                  lyric: _displayedLyric,
                  showSheetMusic: FeatureFlags.showSheetMusic,
                  localPartitionPath: _localPartitionPath,
                  partitionDownloading: _partitionDownloading,
                  onOpenPartitionExternally: _openPartitionExternally,
                  onDownloadPartition: _downloadThenOpenPartition,
                  bottomContentPadding: audioBarBottomPadding,
                ),
              ),
            ],
          ),
          if (showAudioBar)
            Positioned(
              left: 14,
              right: 14,
              bottom: 10 + bottomInset,
              child: ListenableBuilder(
                listenable: Listenable.merge([_audioPosition, _audioDuration]),
                builder: (context, _) {
                  return _FloatingAudioPlayerBar(
                    expandProgress: 1,
                    title: _displayedLyric.songTitle.capitalize,
                    position: _audioPosition.value,
                    duration: _audioDuration.value,
                    isDownloading: _audioDownloading,
                    isReady: hasLocalAudio && !_audioDownloading,
                    playerState: _audioPlayer.state,
                    onSeekPreview: (position) {
                      _isSeeking = true;
                      _audioPosition.value = position;
                    },
                    onSeekEnd: (position) async {
                      _isSeeking = false;
                      await _seekTo(position);
                    },
                    onSeekRelative: _seekRelative,
                    onPlayTap: _handleAudioPlayTap,
                    onExpand: () {},
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// Used by the commented full expanded player layout below.
// ignore: unused_element
String _formatPlayerDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

bool _isImagePartitionPath(String path) {
  final ext = path.split('.').last.toLowerCase();
  return const {'png', 'jpg', 'jpeg', 'webp'}.contains(ext);
}

bool _isPdfPartitionPath(String path) =>
    path.split('.').last.toLowerCase() == 'pdf';

/// Floating music player for the lyrics tab.
///
/// Default UI is the compact (minified) player. The previous full expanded
/// layout is kept below, commented out, for easy restoration.
class _FloatingAudioPlayerBar extends StatelessWidget {
  const _FloatingAudioPlayerBar({
    required this.expandProgress,
    required this.title,
    required this.position,
    required this.duration,
    required this.isDownloading,
    required this.isReady,
    required this.playerState,
    required this.onSeekPreview,
    required this.onSeekEnd,
    required this.onSeekRelative,
    required this.onPlayTap,
    required this.onExpand,
  });

  /// Kept for chrome animation coupling; mini player is always shown.
  final double expandProgress;
  final String title;
  final Duration position;
  final Duration duration;
  final bool isDownloading;
  final bool isReady;
  final PlayerState playerState;
  final ValueChanged<Duration> onSeekPreview;
  final ValueChanged<Duration> onSeekEnd;
  final ValueChanged<Duration> onSeekRelative;
  final VoidCallback onPlayTap;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final canSeek = isReady && duration.inMilliseconds > 0;
    final progress = canSeek
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final l10n = AppLocalizations.of(context)!;
    final isPlaying = playerState == PlayerState.playing;
    final muted = scheme.onSurface.withValues(alpha: isDark ? 0.55 : 0.45);
    final statusLabel = isDownloading
        ? l10n.audioDownloading
        : isReady
        ? (isPlaying ? l10n.audioNowPlaying : l10n.audioReadyToPlay)
        : l10n.audioTapToDownload;

    // Kept for the commented expanded layout (expandProgress).
    // ignore: unused_local_variable
    final _ = expandProgress;
    const radius = 26.0;

    return Material(
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.5 : 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: scheme.primary.withValues(alpha: isDark ? 0.32 : 0.14),
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF2C231F), Color(0xFF181412)]
                : const [Color(0xFFFFFCF9), Color(0xFFF8EDE6)],
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: isDark ? 0.12 : 0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      scheme.primary.withValues(alpha: 0.15),
                      scheme.primary,
                      scheme.primary.withValues(alpha: 0.15),
                    ],
                  ),
                ),
              ),
            ),
            _MinimizedAudioPlayerContent(
              title: title,
              duration: duration,
              progress: progress,
              canSeek: canSeek,
              isDownloading: isDownloading,
              isReady: isReady,
              isPlaying: isPlaying,
              statusLabel: statusLabel,
              muted: muted,
              onSeekPreview: onSeekPreview,
              onSeekEnd: onSeekEnd,
              onSeekRelative: onSeekRelative,
              onPlayTap: onPlayTap,
              onExpand: onExpand,
            ),
            /*
            // ── Full expanded player (initial version) ──────────────────────
            // Restore by swapping this block with the mini content above and
            // driving visibility with [expandProgress] (t).
            ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: t,
                child: Opacity(
                  opacity: t,
                  child: IgnorePointer(
                    ignoring: t < 0.9,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  scheme.primary.withValues(alpha: 0.15),
                                  scheme.primary,
                                  scheme.primary.withValues(alpha: 0.15),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          scheme.primary.withValues(
                                            alpha: 0.16,
                                          ),
                                          scheme.primary.withValues(
                                            alpha: 0.06,
                                          ),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: scheme.primary.withValues(
                                          alpha: 0.18,
                                        ),
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Padding(
                                      padding: const EdgeInsets.all(7),
                                      child: Image.asset(
                                        BrandAssets.logoOf(context),
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.fraunces(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            height: 1.15,
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            if (isPlaying) ...[
                                              _PlayingDots(
                                                color: scheme.primary,
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            Flexible(
                                              child: Text(
                                                statusLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.15,
                                                  color: isPlaying
                                                      ? scheme.primary
                                                            .withValues(
                                                              alpha: isDark
                                                                  ? 0.95
                                                                  : 0.85,
                                                            )
                                                      : muted,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _PlayerTransportButton(
                                    onPressed: isDownloading ? null : onPlayTap,
                                    primary: scheme.primary,
                                    onPrimary: scheme.onPrimary,
                                    child: isDownloading
                                        ? AppProgressIndicator(
                                            size: 20,
                                            strokeWidth: 2.4,
                                            color: scheme.onPrimary,
                                            trackColor: scheme.onPrimary
                                                .withValues(alpha: 0.25),
                                          )
                                        : Icon(
                                            isReady
                                                ? (isPlaying
                                                      ? LucideIcons.pause
                                                      : LucideIcons.play)
                                                : LucideIcons.download,
                                            size: 22,
                                            color: scheme.onPrimary,
                                          ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4,
                                  trackShape:
                                      const RoundedRectSliderTrackShape(),
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 7.5,
                                    elevation: 1.5,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 16,
                                  ),
                                  activeTrackColor: scheme.primary,
                                  inactiveTrackColor: scheme.primary.withValues(
                                    alpha: 0.14,
                                  ),
                                  thumbColor: scheme.primary,
                                  overlayColor: scheme.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                ),
                                child: Slider(
                                  value: progress,
                                  onChanged: canSeek
                                      ? (value) {
                                          onSeekPreview(
                                            Duration(
                                              milliseconds:
                                                  (duration.inMilliseconds *
                                                          value)
                                                      .round(),
                                            ),
                                          );
                                        }
                                      : null,
                                  onChangeEnd: canSeek
                                      ? (value) {
                                          onSeekEnd(
                                            Duration(
                                              milliseconds:
                                                  (duration.inMilliseconds *
                                                          value)
                                                      .round(),
                                            ),
                                          );
                                        }
                                      : null,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(2, 0, 2, 2),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 40,
                                      child: Text(
                                        _formatPlayerDuration(position),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          color: muted,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          _SeekChip(
                                            icon: LucideIcons.rotateCcw,
                                            enabled: canSeek,
                                            onTap: () => onSeekRelative(
                                              const Duration(seconds: -5),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          _SeekChip(
                                            icon: LucideIcons.rotateCw,
                                            enabled: canSeek,
                                            onTap: () => onSeekRelative(
                                              const Duration(seconds: 5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 40,
                                      child: Text(
                                        _formatPlayerDuration(duration),
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          color: muted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            */
          ],
        ),
      ),
    );
  }
}

class _MinimizedAudioPlayerContent extends StatelessWidget {
  const _MinimizedAudioPlayerContent({
    required this.title,
    required this.duration,
    required this.progress,
    required this.canSeek,
    required this.isDownloading,
    required this.isReady,
    required this.isPlaying,
    required this.statusLabel,
    required this.muted,
    required this.onSeekPreview,
    required this.onSeekEnd,
    required this.onSeekRelative,
    required this.onPlayTap,
    required this.onExpand,
  });

  final String title;
  final Duration duration;
  final double progress;
  final bool canSeek;
  final bool isDownloading;
  final bool isReady;
  final bool isPlaying;
  final String statusLabel;
  final Color muted;
  final ValueChanged<Duration> onSeekPreview;
  final ValueChanged<Duration> onSeekEnd;
  final ValueChanged<Duration> onSeekRelative;
  final VoidCallback onPlayTap;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onExpand,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.fraunces(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              if (isPlaying) ...[
                                _PlayingDots(color: scheme.primary),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  statusLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: isPlaying
                                        ? scheme.primary.withValues(
                                            alpha: isDark ? 0.95 : 0.85,
                                          )
                                        : muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SeekChip(
                icon: LucideIcons.rotateCcw,
                enabled: canSeek,
                onTap: () => onSeekRelative(const Duration(seconds: -5)),
              ),
              const SizedBox(width: 6),
              _PlayerTransportButton(
                onPressed: isDownloading ? null : onPlayTap,
                primary: scheme.primary,
                onPrimary: scheme.onPrimary,
                compact: true,
                child: isDownloading
                    ? AppProgressIndicator(
                        size: 16,
                        strokeWidth: 2.2,
                        color: scheme.onPrimary,
                        trackColor: scheme.onPrimary.withValues(alpha: 0.25),
                      )
                    : Icon(
                        isReady
                            ? (isPlaying ? LucideIcons.pause : LucideIcons.play)
                            : LucideIcons.download,
                        size: 18,
                        color: scheme.onPrimary,
                      ),
              ),
              const SizedBox(width: 6),
              _SeekChip(
                icon: LucideIcons.rotateCw,
                enabled: canSeek,
                onTap: () => onSeekRelative(const Duration(seconds: 5)),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              trackShape: const RoundedRectSliderTrackShape(),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 3.5,
                elevation: 0.5,
              ),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 8),
              activeTrackColor: scheme.primary,
              inactiveTrackColor: scheme.primary.withValues(alpha: 0.14),
              thumbColor: scheme.primary,
              overlayColor: scheme.primary.withValues(alpha: 0.1),
              padding: EdgeInsets.zero,
            ),
            child: SizedBox(
              height: 20,
              child: Slider(
                value: progress,
                onChanged: canSeek
                    ? (value) {
                        onSeekPreview(
                          Duration(
                            milliseconds: (duration.inMilliseconds * value)
                                .round(),
                          ),
                        );
                      }
                    : null,
                onChangeEnd: canSeek
                    ? (value) {
                        onSeekEnd(
                          Duration(
                            milliseconds: (duration.inMilliseconds * value)
                                .round(),
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayingDots extends StatefulWidget {
  const _PlayingDots({required this.color});

  final Color color;

  @override
  State<_PlayingDots> createState() => _PlayingDotsState();
}

class _PlayingDotsState extends State<_PlayingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_controller.value + i * 0.22) % 1.0;
            final h = 4.0 + 6.0 * (1 - (2 * t - 1).abs());
            return Padding(
              padding: EdgeInsets.only(right: i == 2 ? 0 : 2),
              child: Container(
                width: 2.5,
                height: h,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _PlayerTransportButton extends StatelessWidget {
  const _PlayerTransportButton({
    required this.onPressed,
    required this.primary,
    required this.onPrimary,
    required this.child,
    this.compact = false,
  });

  final VoidCallback? onPressed;
  final Color primary;
  final Color onPrimary;
  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 40.0 : 50.0;
    return Material(
      color: primary,
      shape: const CircleBorder(),
      elevation: compact ? 2 : 3,
      shadowColor: primary.withValues(alpha: 0.4),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _SeekChip extends StatelessWidget {
  const _SeekChip({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: 0.28);
    return Material(
      color: enabled
          ? scheme.primary.withValues(alpha: 0.09)
          : scheme.onSurface.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}

class _DetailTabBody extends StatelessWidget {
  const _DetailTabBody({
    required this.pageController,
    required this.onPageChanged,
    required this.lyric,
    required this.showSheetMusic,
    required this.localPartitionPath,
    required this.partitionDownloading,
    required this.onOpenPartitionExternally,
    required this.onDownloadPartition,
    required this.bottomContentPadding,
  });

  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final Lyric lyric;
  final bool showSheetMusic;
  final String? localPartitionPath;
  final bool partitionDownloading;
  final ValueChanged<String> onOpenPartitionExternally;
  final VoidCallback onDownloadPartition;
  final double bottomContentPadding;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView(
            controller: pageController,
            onPageChanged: onPageChanged,
            children: [
              _TabPageScroll(
                bottomPadding: bottomContentPadding,
                showWatermark: true,
                child: _LyricsTabContent(lyric: lyric),
              ),
              if (showSheetMusic)
                _TabPageScroll(
                  bottomPadding: bottomContentPadding,
                  center: true,
                  child: _SheetMusicTabContent(
                    lyric: lyric,
                    localPartitionPath: localPartitionPath,
                    partitionDownloading: partitionDownloading,
                    onOpenPartitionExternally: onOpenPartitionExternally,
                    onDownloadPartition: onDownloadPartition,
                  ),
                ),
              _TabPageScroll(
                bottomPadding: bottomContentPadding,
                center: !lyric.hasHistory,
                child: _SongHistoryTabContent(lyric: lyric),
              ),
              _TabPageScroll(
                bottomPadding: bottomContentPadding,
                child: ProjectionTabContent(lyric: lyric),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabPageScroll extends StatelessWidget {
  const _TabPageScroll({
    required this.child,
    required this.bottomPadding,
    this.center = false,
    this.showWatermark = false,
  });

  final Widget child;
  final double bottomPadding;
  final bool center;
  final bool showWatermark;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = center
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - bottomPadding).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(child: child),
              )
            : child;

        final scrollView = SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: content,
        );

        if (!showWatermark) return scrollView;

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final watermarkWidth = constraints.maxWidth;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Fixed viewport watermark — does not scroll with lyrics.
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomPadding * 0.35),
                  child: Center(
                    child: Image.asset(
                      BrandAssets.logoOf(context),
                      width: watermarkWidth,
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.center,
                      opacity: AlwaysStoppedAnimation(isDark ? 0.09 : 0.12),
                      cacheWidth: imageCachePx(context, watermarkWidth),
                      filterQuality: FilterQuality.low,
                    ),
                  ),
                ),
              ),
            ),
            scrollView,
          ],
        );
      },
    );
  }
}

class _LyricsTabContent extends StatelessWidget {
  const _LyricsTabContent({required this.lyric});

  final Lyric lyric;

  @override
  Widget build(BuildContext context) {
    final chorusPlain = lyric.chorus.stripHtmlTags;
    final verses = lyric.enLyrics;
    final scheme = Theme.of(context).colorScheme;
    final numberPrefix = lyric.displayNumber.isNotEmpty
        ? '${lyric.displayNumber}. '
        : '';
    final titleText = '$numberPrefix${lyric.songTitle.capitalize}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titleText,
            style: GoogleFonts.fraunces(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: scheme.onSurface,
            ),
          ),
          if (lyric.author.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              lyric.author,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.65),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 10),
          _MetadataChips(lyric: lyric),
          const SizedBox(height: 20),
          if (verses.isNotEmpty) LyricItem(index: 1, verse: verses.first),
          if (chorusPlain.isNotEmpty) ...[
            const SizedBox(height: 28),
            _ChorusBlock(chorus: lyric.chorus),
          ],
          if (verses.length > 1)
            ...verses.skip(1).toList().asMap().entries.map((entry) {
              final verseIndex = entry.key + 2;
              return Padding(
                padding: const EdgeInsets.only(top: 28),
                child: LyricItem(verse: entry.value, index: verseIndex),
              );
            }),
        ],
      ),
    );
  }
}

class _MetadataChips extends StatelessWidget {
  const _MetadataChips({required this.lyric});

  final Lyric lyric;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final year = lyric.displayYear.isNotEmpty
        ? lyric.displayYear
        : l10n.notAvailable;
    final key = lyric.key.isNotEmpty ? lyric.key : l10n.notAvailable;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _MetadataChip(label: l10n.composedLabel, value: year),
        _MetadataChip(label: l10n.keyLabel, value: key),
      ],
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark
        ? AppThemeColors.darkTrack(scheme)
        : AppThemeColors.lightTrack;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label · ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetMusicTabContent extends StatelessWidget {
  const _SheetMusicTabContent({
    required this.lyric,
    required this.localPartitionPath,
    required this.partitionDownloading,
    required this.onOpenPartitionExternally,
    required this.onDownloadPartition,
  });

  final Lyric lyric;
  final String? localPartitionPath;
  final bool partitionDownloading;
  final ValueChanged<String> onOpenPartitionExternally;
  final VoidCallback onDownloadPartition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final path = localPartitionPath;
    final hasLocal = path != null;
    final hasRemote = lyric.partitionUrl.isNotEmpty;

    if (hasLocal && _isImagePartitionPath(path)) {
      return _PartitionImageView(
        key: ValueKey('sheet_music_image_$path'),
        path: path,
      );
    }

    if (hasLocal && _isPdfPartitionPath(path)) {
      return _PartitionPdfView(
        key: ValueKey('sheet_music_pdf_$path'),
        path: path,
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bodyText = hasLocal
        ? l10n.partitionSavedLocal
        : hasRemote
        ? l10n.partitionTapDownload
        : l10n.partitionNone;
    const radius = 24.0;
    const borderWidth = 1.5;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      child: SizedBox(
        width: double.infinity,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withValues(alpha: isDark ? 0.55 : 0.35),
                scheme.primary.withValues(alpha: isDark ? 0.18 : 0.08),
                scheme.primary.withValues(alpha: isDark ? 0.45 : 0.28),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: isDark ? 0.1 : 0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(borderWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - borderWidth),
            child: ColoredBox(
              color: Colors.transparent,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF2C231F), Color(0xFF181412)]
                        : const [Color(0xFFFFFCF9), Color(0xFFF8EDE6)],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 3,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            scheme.primary.withValues(alpha: 0.12),
                            scheme.primary,
                            scheme.primary.withValues(alpha: 0.12),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    scheme.primary.withValues(alpha: 0.16),
                                    scheme.primary.withValues(alpha: 0.06),
                                  ],
                                ),
                                border: Border.all(
                                  color: scheme.primary.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Icon(
                                hasLocal
                                    ? LucideIcons.fileMusic
                                    : hasRemote
                                    ? LucideIcons.download
                                    : LucideIcons.music,
                                size: 26,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.sheetMusicHeading,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fraunces(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            bodyText,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.ibmPlexSans(
                              fontSize: 13.5,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurface.withValues(alpha: 0.55),
                            ),
                          ),
                          if (hasLocal || hasRemote) ...[
                            const SizedBox(height: 22),
                            if (partitionDownloading)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(8),
                                  child: AppProgressIndicator(),
                                ),
                              )
                            else
                              Center(
                                child: FilledButton.icon(
                                  onPressed: hasLocal
                                      ? () => onOpenPartitionExternally(path)
                                      : onDownloadPartition,
                                  icon: Icon(
                                    hasLocal
                                        ? LucideIcons.externalLink
                                        : LucideIcons.download,
                                    size: 18,
                                  ),
                                  label: Text(
                                    hasLocal
                                        ? l10n.openExternally
                                        : l10n.download,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LyricItem extends ConsumerWidget {
  const LyricItem({super.key, required this.verse, required this.index});

  final String verse;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fontSize = ref.watch(fontSizeProvider);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LyricSectionLabel(label: l10n.verseLabel(index)),
        const SizedBox(height: 10),
        _FrauncesLyricLines(
          lines: verse.lyricLines,
          fontSize: fontSize,
          color: scheme.onSurface,
        ),
      ],
    );
  }
}

class _ChorusBlock extends ConsumerWidget {
  const _ChorusBlock({required this.chorus});

  final String chorus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fontSize = ref.watch(fontSizeProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LyricSectionLabel(label: l10n.chorusSectionLabel),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: isDark ? 0.16 : 0.07),
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: scheme.primary, width: 4)),
          ),
          child: _FrauncesLyricLines(
            lines: chorus.lyricLines,
            fontSize: fontSize,
            color: scheme.onSurface,
            italic: true,
          ),
        ),
      ],
    );
  }
}

class _LyricSectionLabel extends StatelessWidget {
  const _LyricSectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: scheme.primary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        height: 1.2,
      ),
    );
  }
}

class _FrauncesLyricLines extends StatelessWidget {
  const _FrauncesLyricLines({
    required this.lines,
    required this.fontSize,
    required this.color,
    this.italic = false,
  });

  final List<String> lines;
  final double fontSize;
  final Color color;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();

    return Text(
      lines.join('\n'),
      textAlign: TextAlign.start,
      style: GoogleFonts.fraunces(
        fontSize: fontSize,
        height: 1.55,
        color: color,
        fontWeight: FontWeight.w400,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      ),
    );
  }
}

/// Renders a locally cached image partition (PNG / JPG / WEBP) with
/// pinch-to-zoom and double-tap reset via [InteractiveViewer].
class _PartitionImageView extends StatelessWidget {
  const _PartitionImageView({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Reserve most of the visible screen for the image. Using a concrete
    // height avoids the "Expanded inside unbounded Column" layout error that
    // occurs when this widget is placed inside a SliverList.
    final screenH = MediaQuery.sizeOf(context).height;
    final viewerHeight = screenH * 0.78;
    final fabClearance = screenH * 0.12;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = scheme.onSurface.withValues(alpha: 0.5);

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? AppThemeColors.darkTrack(scheme)
                    : AppThemeColors.lightTrack,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.1),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.zoomIn, size: 14, color: muted),
                  const SizedBox(width: 6),
                  Text(
                    l10n.pinchToZoom,
                    style: GoogleFonts.ibmPlexSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: isDark ? 0.24 : 0.1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(
                      alpha: isDark ? 0.08 : 0.05,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: ColoredBox(
                  color: isDark
                      ? const Color(0xFF1A1614)
                      : const Color(0xFFFFFCF9),
                  child: SizedBox(
                    height: viewerHeight,
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5.0,
                      child: Image.file(
                        File(path),
                        fit: BoxFit.contain,
                        cacheWidth: imageCachePx(
                          context,
                          MediaQuery.sizeOf(context).width,
                        ),
                        cacheHeight: imageCachePx(context, viewerHeight),
                        errorBuilder: (_, _, _) => Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.imageOff,
                                size: 48,
                                color: scheme.onSurface.withValues(alpha: 0.35),
                              ),
                              const SizedBox(height: 8),
                              Text(l10n.couldNotDisplayImage),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: fabClearance),
        ],
      ),
    );
  }
}

/// In-app PDF viewer using [pdfx_lite] (Android PdfRenderer / iOS CGPDF).
///
/// No bundled Pdfium — keeps the Play download size down. Password-protected
/// files work on iOS and Android 15+; older Android falls back to an external
/// viewer via [OpenFile].
class _PartitionPdfView extends StatefulWidget {
  const _PartitionPdfView({super.key, required this.path});

  final String path;

  @override
  State<_PartitionPdfView> createState() => _PartitionPdfViewState();
}

class _PartitionPdfViewState extends State<_PartitionPdfView> {
  late PdfControllerPinch _controller;
  Object? _openError;
  int _pageCount = 0;
  int _currentPage = 1;
  bool _isReady = false;
  bool _needsExternalViewer = false;
  bool _isPromptingPassword = false;

  static const double _minZoom = 1.0;
  static const double _maxZoom = 5.0;
  static const Duration _pageAnim = Duration(milliseconds: 280);

  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(document: _openDocument());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _PartitionPdfView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path == widget.path) return;
    setState(() {
      _openError = null;
      _pageCount = 0;
      _currentPage = 1;
      _isReady = false;
      _needsExternalViewer = false;
    });
    _controller.loadDocument(_openDocument());
  }

  Future<PdfDocument> _openDocument({String? password}) async {
    try {
      return await PdfDocument.openFile(widget.path, password: password);
    } on PdfPasswordProtectedException {
      if (password != null) {
        // Wrong password — re-prompt.
        final retry = await _promptForPassword(incorrect: true);
        if (retry == null || retry.isEmpty) {
          throw const _PdfOpenCancelled();
        }
        return _openDocument(password: retry);
      }
      final supported = await PdfDocument.isPasswordSupported();
      if (!supported) {
        throw const _PdfNeedsExternalViewer();
      }
      final entered = await _promptForPassword(incorrect: false);
      if (entered == null || entered.isEmpty) {
        throw const _PdfOpenCancelled();
      }
      return _openDocument(password: entered);
    } on PdfPasswordUnsupportedException {
      throw const _PdfNeedsExternalViewer();
    }
  }

  Future<String?> _promptForPassword({required bool incorrect}) async {
    if (_isPromptingPassword || !mounted) return null;
    _isPromptingPassword = true;
    final l10n = AppLocalizations.of(context)!;
    try {
      final field = TextEditingController();
      final password = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(l10n.pdfPasswordRequiredTitle),
            content: TextField(
              controller: field,
              autofocus: true,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.pdfPasswordLabel,
                errorText: incorrect ? l10n.pdfPasswordIncorrect : null,
              ),
              onSubmitted: (value) => Navigator.pop(dialogContext, value),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, field.text),
                child: Text(l10n.pdfPasswordOpen),
              ),
            ],
          );
        },
      );
      field.dispose();
      return password;
    } finally {
      _isPromptingPassword = false;
    }
  }

  Future<void> _goToPage(int pageOneBased) async {
    await _controller.animateToPage(
      pageNumber: pageOneBased,
      duration: _pageAnim,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openExternally() async {
    final result = await OpenFile.open(widget.path);
    if (!mounted || result.type == ResultType.done) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.couldNotOpenFile(result.message),
        ),
      ),
    );
  }

  void _onDocumentLoaded(PdfDocument document) {
    if (!mounted) return;
    setState(() {
      _pageCount = document.pagesCount;
      _currentPage = 1;
      _isReady = true;
      _openError = null;
      _needsExternalViewer = false;
    });
  }

  void _onDocumentError(Object error) {
    if (!mounted) return;
    setState(() {
      _isReady = false;
      if (error is _PdfNeedsExternalViewer) {
        _needsExternalViewer = true;
        _openError = null;
      } else if (error is _PdfOpenCancelled) {
        _needsExternalViewer = false;
        _openError = error;
      } else {
        _needsExternalViewer = false;
        _openError = error;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenH = MediaQuery.sizeOf(context).height;
    final viewerHeight = screenH * 0.78;
    final fabClearance = screenH * 0.12;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurface.withValues(alpha: 0.55);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pdfBg = isDark ? const Color(0xFF1A1614) : const Color(0xFFFFFCF9);

    return ColoredBox(
      color: bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? AppThemeColors.darkTrack(scheme)
                    : AppThemeColors.lightTrack,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.1),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.moveHorizontal, size: 14, color: muted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.pinchToZoomPdf,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.ibmPlexSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: muted,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ColoredBox(
            color: pdfBg,
            child: SizedBox(
              width: double.infinity,
              height: viewerHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PdfViewPinch(
                    key: ValueKey<String>(widget.path),
                    controller: _controller,
                    scrollDirection: Axis.horizontal,
                    padding: 0,
                    minScale: _minZoom,
                    maxScale: _maxZoom,
                    backgroundDecoration: BoxDecoration(color: pdfBg),
                    onDocumentLoaded: _onDocumentLoaded,
                    onDocumentError: _onDocumentError,
                    onPageChanged: (page) {
                      if (!mounted) return;
                      setState(() {
                        _currentPage = page;
                        _pageCount = _controller.pagesCount ?? _pageCount;
                      });
                    },
                    builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
                      options: const DefaultBuilderOptions(
                        loaderSwitchDuration: Duration.zero,
                      ),
                      documentLoaderBuilder: (_) => const SizedBox.shrink(),
                      pageLoaderBuilder: (_) => const SizedBox.shrink(),
                      errorBuilder: (_, error) => const SizedBox.shrink(),
                    ),
                  ),
                  if (!_isReady && _openError == null && !_needsExternalViewer)
                    ColoredBox(
                      color: pdfBg.withValues(alpha: 0.92),
                      child: const Center(child: AppProgressIndicator()),
                    ),
                  if (_needsExternalViewer)
                    ColoredBox(
                      color: pdfBg.withValues(alpha: 0.96),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.pdfPasswordRequiredTitle,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.ibmPlexSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.pdfPasswordUnsupportedBody,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _openExternally,
                                icon: const Icon(LucideIcons.externalLink),
                                label: Text(l10n.openExternally),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_openError != null && !_needsExternalViewer)
                    ColoredBox(
                      color: pdfBg.withValues(alpha: 0.96),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            _openError is _PdfOpenCancelled
                                ? l10n.pdfOpenCancelled
                                : l10n.couldNotDisplayPdf('$_openError'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  if (_isReady)
                    IgnorePointer(
                      child: _PartitionPdfScrollCueOverlay(
                        currentPage: _currentPage,
                        pageCount: _pageCount,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_isReady && _pageCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppThemeColors.darkTrack(scheme)
                      : AppThemeColors.lightTrack,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: scheme.primary.withValues(
                      alpha: isDark ? 0.22 : 0.1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.previousPage,
                      onPressed: _currentPage > 1
                          ? () => _goToPage(_currentPage - 1)
                          : null,
                      icon: const Icon(LucideIcons.chevronLeft),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.pdfPageIndicator(_currentPage, _pageCount),
                          style: GoogleFonts.ibmPlexSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        if (_pageCount > 1)
                          _PartitionPdfPageDots(
                            currentPage: _currentPage,
                            pageCount: _pageCount,
                          ),
                      ],
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.nextPage,
                      onPressed: _currentPage < _pageCount
                          ? () => _goToPage(_currentPage + 1)
                          : null,
                      icon: const Icon(LucideIcons.chevronRight),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: fabClearance),
        ],
      ),
    );
  }
}

class _PdfNeedsExternalViewer implements Exception {
  const _PdfNeedsExternalViewer();
}

class _PdfOpenCancelled implements Exception {
  const _PdfOpenCancelled();
}

/// Pill-shaped dots under the numeric page label (carousel indicator).
class _PartitionPdfPageDots extends StatelessWidget {
  const _PartitionPdfPageDots({
    required this.currentPage,
    required this.pageCount,
  });

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxDots = pageCount.clamp(1, 8);
    // Map current page into a capped indicator window for long PDFs.
    final activeDot = pageCount <= maxDots
        ? (currentPage - 1).clamp(0, maxDots - 1)
        : (((currentPage - 1) / (pageCount - 1)) * (maxDots - 1)).round().clamp(
            0,
            maxDots - 1,
          );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: List.generate(maxDots, (i) {
          final active = i == activeDot;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: active ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: active
                    ? scheme.primary
                    : scheme.outline.withValues(alpha: 0.4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Subtle side chevrons when more pages exist in that direction (scroll cue).
class _PartitionPdfScrollCueOverlay extends StatelessWidget {
  const _PartitionPdfScrollCueOverlay({
    required this.currentPage,
    required this.pageCount,
  });

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    if (pageCount <= 1) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final cueColor = scheme.primary.withValues(alpha: 0.32);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (currentPage > 1)
          Positioned(
            left: 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: Icon(LucideIcons.chevronLeft, size: 40, color: cueColor),
            ),
          ),
        if (currentPage < pageCount)
          Positioned(
            right: 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: Icon(LucideIcons.chevronRight, size: 40, color: cueColor),
            ),
          ),
      ],
    );
  }
}

class _SongHistoryTabContent extends StatelessWidget {
  const _SongHistoryTabContent({required this.lyric});

  final Lyric lyric;

  @override
  Widget build(BuildContext context) {
    if (lyric.hasHistory) {
      return Padding(
        key: const ValueKey('song_history'),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HymnTextDisplay(
              text: lyric.history,
              textAlign: TextAlign.start,
              lineHeight: 1.55,
            ),
          ],
        ),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('song_history_empty'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.bookOpenText,
              size: 40,
              color: scheme.primary.withValues(alpha: 0.75),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.songHistoryComingSoonTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.fraunces(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.songHistoryComingSoonBody,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.6),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double extent;
  final String lyricsLabel;
  final String sheetMusicLabel;
  final bool showSheetMusic;
  final String projectionLabel;
  final String songHistoryLabel;
  final int selectedIndex;
  final Function(int) onTabSelected;
  final bool isEnglish;
  final String frenchLabel;
  final String englishLabel;
  final VoidCallback onSelectFrench;
  final VoidCallback onSelectEnglish;

  _TabHeaderDelegate({
    required this.extent,
    required this.lyricsLabel,
    required this.sheetMusicLabel,
    required this.showSheetMusic,
    required this.projectionLabel,
    required this.songHistoryLabel,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.isEnglish,
    required this.frenchLabel,
    required this.englishLabel,
    required this.onSelectFrench,
    required this.onSelectEnglish,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppThemeColors.darkTrack(scheme)
        : AppThemeColors.lightTrack;
    final labels = <String>[
      lyricsLabel,
      if (showSheetMusic) sheetMusicLabel,
      songHistoryLabel,
      projectionLabel,
    ];

    return SizedBox(
      height: extent,
      child: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < labels.length; i++)
                        _DetailTabBarItem(
                          label: labels[i],
                          selected: selectedIndex == i,
                          onTap: () => onTabSelected(i),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              LanguageToggle(
                subtle: true,
                isEnglish: isEnglish,
                frenchLabel: frenchLabel,
                englishLabel: englishLabel,
                onSelectFrench: onSelectFrench,
                onSelectEnglish: onSelectEnglish,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  double get maxExtent => extent;

  @override
  double get minExtent => extent;

  @override
  bool shouldRebuild(covariant _TabHeaderDelegate oldDelegate) {
    return oldDelegate.extent != extent ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.isEnglish != isEnglish ||
        oldDelegate.lyricsLabel != lyricsLabel ||
        oldDelegate.sheetMusicLabel != sheetMusicLabel ||
        oldDelegate.showSheetMusic != showSheetMusic ||
        oldDelegate.projectionLabel != projectionLabel ||
        oldDelegate.songHistoryLabel != songHistoryLabel;
  }
}

class _DetailTabBarItem extends StatelessWidget {
  const _DetailTabBarItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = scheme.onSurface.withValues(alpha: 0.34);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: isDark ? 0.14 : 0.07)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: GoogleFonts.ibmPlexSans(
              fontSize: 12,
              height: 1.1,
              letterSpacing: 0.05,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? scheme.primary : muted,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
