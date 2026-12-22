import 'dart:async';

import 'package:aog_hymns_app/app/access/trial_access_provider.dart';
import 'package:aog_hymns_app/app/locale/locale_provider.dart';
import 'package:aog_hymns_app/app/lyric/lyric_controller.dart';
import 'package:aog_hymns_app/app/lyric/screens/lyric_detail_screen.dart';
import 'package:aog_hymns_app/app/lyric/screens/lyric_list_screen.dart';
import 'package:aog_hymns_app/app/payment/payment_provider.dart';
import 'package:aog_hymns_app/app/payment/purchase_completed_dialog.dart';
import 'package:aog_hymns_app/app/payment/purchase_success_feedback.dart';
import 'package:aog_hymns_app/app/payment/unlock_paywall_screen.dart';
import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:aog_hymns_app/core/services/notifications/notification_launch.dart';
import 'package:aog_hymns_app/core/utils/lyric_lookup.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// After splash: hymn list, with a blocking unlock dialog when not purchased.
class AppAccessHost extends ConsumerStatefulWidget {
  const AppAccessHost({super.key});

  @override
  ConsumerState<AppAccessHost> createState() => _AppAccessHostState();
}

class _AppAccessHostState extends ConsumerState<AppAccessHost> {
  @override
  void initState() {
    super.initState();
    NotificationLaunch.instance.revision.addListener(_onNotificationTap);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_openFromNotification());
    });
  }

  @override
  void dispose() {
    NotificationLaunch.instance.revision.removeListener(_onNotificationTap);
    super.dispose();
  }

  void _onNotificationTap() {
    if (mounted) unawaited(_openFromNotification());
  }

  Future<void> _openFromNotification() async {
    final launch = NotificationLaunch.instance;
    if (!launch.pending) return;

    final hymnNumber = launch.hymnNumber;
    if (hymnNumber == null || hymnNumber.isEmpty) {
      launch.take();
      return;
    }

    if (ref.read(currentTrialAccessProvider).showPaywall) {
      launch.take();
      return;
    }

    final french = ref.read(deviceLocaleProvider) == LanguageEnum.fr.name;
    final asyncLyrics = french
        ? ref.read(frenchHymnProvider)
        : ref.read(englishHymnProvider);
    if (asyncLyrics.isLoading) return;

    launch.take();
    final lyrics = asyncLyrics.asData?.value;
    if (lyrics == null || !mounted) return;
    final lyric = findLyricByHymnNumber(lyrics, hymnNumber);
    if (lyric == null) return;
    _pushDetail(lyric);
  }

  void _pushDetail(Lyric lyric) {
    final nav = Navigator.of(context);
    nav.popUntil((route) => route.isFirst);
    nav.push(
      MaterialPageRoute<void>(builder: (_) => LyricDetailScreen(lyric: lyric)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trial = ref.watch(currentTrialAccessProvider);

    if (NotificationLaunch.instance.pending) {
      ref.watch(englishHymnProvider);
      ref.watch(frenchHymnProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openFromNotification());
      });
    }

    ref.listen(purchaseProvider, (previous, next) {
      final feedbackKind = purchaseSuccessFeedbackKind(previous, next);
      if (feedbackKind == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        switch (feedbackKind) {
          case PurchaseSuccessFeedbackKind.purchase:
            showPurchaseCompletedDialog(
              context,
              formattedPrice: next.formattedPrice,
            );
          case PurchaseSuccessFeedbackKind.restore:
            showUnlockSuccessDialog(context);
        }
      });
    });

    final blockBackDuringPurchase = ref.watch(
      purchaseProvider.select(
        (s) => s.isAuthenticating || s.isPurchasing || s.isRestoring,
      ),
    );

    return PopScope(
      canPop: !trial.showPaywall && !blockBackDuringPurchase,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AbsorbPointer(
            absorbing: trial.showPaywall,
            child: const LyricListScreen(),
          ),
          if (trial.showPaywall) const UnlockPaywallGate(),
        ],
      ),
    );
  }
}
