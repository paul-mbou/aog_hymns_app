import 'dart:async';

import 'package:aog_hymns_app/app/payment/momo_wait_phase.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentPortProvider = Provider<PaymentPort>((ref) {
  throw StateError(
    'paymentPortProvider must be overridden in main_play or main_direct',
  );
});

/// Whether unlock / restore actions are allowed (e.g. Google signed in).
final purchaseActionsEnabledProvider = StreamProvider<bool>((ref) {
  return ref.watch(paymentPortProvider).purchaseActionsEnabled;
});

/// State for the lifetime unlock flow.
class PurchaseState {
  final bool isStoreAvailable;
  final bool hasPremiumAccess;

  /// True after the local unlock flag has been read (avoids paywall flash).
  final bool localAccessResolved;
  final bool isLoadingProduct;
  final bool isAuthenticating;
  final bool isPurchasing;
  final bool isRestoring;
  final String? formattedPrice;
  final String? errorMessage;
  final bool usesStoreSheet;

  /// Seconds left while waiting for MoMo confirmation; null when idle.
  final int? purchaseSecondsLeft;

  /// Direct MoMo wait UX phase; null when not purchasing via MoMo.
  final MoMoWaitPhase? momoWaitPhase;

  const PurchaseState({
    this.isStoreAvailable = false,
    this.hasPremiumAccess = false,
    this.localAccessResolved = false,
    this.isLoadingProduct = false,
    this.isAuthenticating = false,
    this.isPurchasing = false,
    this.isRestoring = false,
    this.formattedPrice,
    this.errorMessage,
    this.usesStoreSheet = true,
    this.purchaseSecondsLeft,
    this.momoWaitPhase,
  });

  bool get isBusy =>
      isLoadingProduct || isAuthenticating || isPurchasing || isRestoring;

  PurchaseState copyWith({
    bool? isStoreAvailable,
    bool? hasPremiumAccess,
    bool? localAccessResolved,
    bool? isLoadingProduct,
    bool? isAuthenticating,
    bool? isPurchasing,
    bool? isRestoring,
    String? formattedPrice,
    String? errorMessage,
    bool? usesStoreSheet,
    int? purchaseSecondsLeft,
    MoMoWaitPhase? momoWaitPhase,
    bool clearError = false,
    bool clearPrice = false,
    bool clearPurchaseSecondsLeft = false,
    bool clearMomoWaitPhase = false,
  }) {
    return PurchaseState(
      isStoreAvailable: isStoreAvailable ?? this.isStoreAvailable,
      hasPremiumAccess: hasPremiumAccess ?? this.hasPremiumAccess,
      localAccessResolved: localAccessResolved ?? this.localAccessResolved,
      isLoadingProduct: isLoadingProduct ?? this.isLoadingProduct,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      isRestoring: isRestoring ?? this.isRestoring,
      formattedPrice: clearPrice
          ? null
          : (formattedPrice ?? this.formattedPrice),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      usesStoreSheet: usesStoreSheet ?? this.usesStoreSheet,
      purchaseSecondsLeft: clearPurchaseSecondsLeft
          ? null
          : (purchaseSecondsLeft ?? this.purchaseSecondsLeft),
      momoWaitPhase: clearMomoWaitPhase
          ? null
          : (momoWaitPhase ?? this.momoWaitPhase),
    );
  }
}

class PurchaseNotifier extends Notifier<PurchaseState> {
  PaymentPort? _port;
  AppLifecycleListener? _lifecycle;
  bool _awaitingPendingPurchase = false;
  int _resumeClearToken = 0;
  Timer? _momoCountdown;

  @override
  PurchaseState build() {
    final port = ref.watch(paymentPortProvider);
    _port = port;
    _lifecycle = AppLifecycleListener(onResume: _onAppResumed);
    ref.onDispose(() {
      _lifecycle?.dispose();
      _stopMoMoCountdown();
    });
    unawaited(_initialize(port));
    return PurchaseState(
      isLoadingProduct: true,
      usesStoreSheet: port.usesStoreSheet,
    );
  }

  Future<void> _initialize(PaymentPort port) async {
    bool available = false;
    bool hasAccess = false;
    try {
      available = await port.isAvailable;
      hasAccess = await port.hasLocalPurchase;
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('purchase.init.failed', e, st);
    }
    if (!ref.mounted) return;

    state = state.copyWith(
      isStoreAvailable: available,
      hasPremiumAccess: hasAccess,
      localAccessResolved: true,
      isLoadingProduct: available,
      usesStoreSheet: port.usesStoreSheet,
      clearError: true,
    );

    if (!available) {
      state = state.copyWith(isLoadingProduct: false);
      return;
    }

    port.listen(_handlePortUpdate);
    unawaited(
      port.resumePending().catchError((Object e, StackTrace st) {
        CrashlyticsService.recordNonFatal('purchase.resumePending.error', e, st);
      }),
    );
    unawaited(
      port.restore(silent: true).catchError((Object e, StackTrace st) {
        CrashlyticsService.recordNonFatal('purchase.silentRestore.error', e, st);
      }),
    );

    try {
      final price = await port.fetchFormattedPrice();
      if (!ref.mounted) return;
      state = state.copyWith(
        formattedPrice: price,
        isLoadingProduct: false,
        errorMessage: price == null && port.usesStoreSheet
            ? 'product_not_found'
            : null,
        clearError: price != null || !port.usesStoreSheet,
      );
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('purchase.productLoad.failed', e, st);
      if (kDebugMode) debugPrint('Payment product load failed: $e');
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingProduct: false,
        errorMessage: 'product_load_failed',
      );
    }
  }

  Future<void> buyPremium(BuildContext context) async {
    final port = _port;
    if (port == null || state.isBusy) return;
    if (port.usesStoreSheet && state.formattedPrice == null) return;

    _awaitingPendingPurchase = false;
    state = state.copyWith(isAuthenticating: true, clearError: true);
    try {
      if (port.requiresAuthForPurchase && !port.purchaseActionsEnabledNow) {
        final signedIn = await port.ensureAuthenticated(context);
        if (!ref.mounted) return;
        if (!signedIn) {
          state = state.copyWith(isAuthenticating: false);
          return;
        }
        // Account just signed in: restore first so an existing purchase or a
        // recently settled MoMo charge unlocks immediately without paying twice.
        await port.restore(silent: true);
        if (!ref.mounted) return;
        if (state.hasPremiumAccess) {
          state = state.copyWith(isAuthenticating: false);
          return;
        }
      }

      if (!context.mounted || !ref.mounted) {
        if (ref.mounted) state = state.copyWith(isAuthenticating: false);
        return;
      }

      state = state.copyWith(isAuthenticating: false, isPurchasing: true);
      MoMoPurchaseDetails? momo;
      if (!port.usesStoreSheet) {
        momo = await port.collectMoMoDetails(context);
        if (!ref.mounted) return;
        if (momo == null) {
          state = state.copyWith(
            isPurchasing: false,
            clearPurchaseSecondsLeft: true,
            clearMomoWaitPhase: true,
          );
          return;
        }
        _startMoMoCountdown();
        state = state.copyWith(momoWaitPhase: MoMoWaitPhase.initiating);
      }
      await port.buy(momo: momo);
    } on StateError catch (e) {
      _awaitingPendingPurchase = false;
      _stopMoMoCountdown();
      if (!ref.mounted) return;
      state = state.copyWith(
        isAuthenticating: false,
        isPurchasing: false,
        errorMessage: e.message,
        clearPurchaseSecondsLeft: true,
        clearMomoWaitPhase: true,
      );
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('purchase.buyPremium.failed', e, st);
      if (kDebugMode) debugPrint('Purchase failed: $e');
      _awaitingPendingPurchase = false;
      _stopMoMoCountdown();
      if (!ref.mounted) return;
      state = state.copyWith(
        isAuthenticating: false,
        isPurchasing: false,
        errorMessage: 'purchase_failed',
        clearPurchaseSecondsLeft: true,
        clearMomoWaitPhase: true,
      );
    }
  }

  Future<void> restorePurchases(BuildContext context) async {
    final port = _port;
    if (port == null || state.isBusy) return;

    state = state.copyWith(isAuthenticating: true, clearError: true);
    try {
      if (port.requiresAuthForPurchase && !port.purchaseActionsEnabledNow) {
        final signedIn = await port.ensureAuthenticated(context);
        if (!ref.mounted) return;
        if (!signedIn) {
          state = state.copyWith(isAuthenticating: false);
          return;
        }
      }

      if (!context.mounted || !ref.mounted) {
        if (ref.mounted) state = state.copyWith(isAuthenticating: false);
        return;
      }

      state = state.copyWith(isAuthenticating: false, isRestoring: true);
      await port.restore();
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!ref.mounted) return;
      if (state.isRestoring && !state.hasPremiumAccess) {
        state = state.copyWith(isRestoring: false);
      }
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('purchase.restore.failed', e, st);
      if (kDebugMode) debugPrint('Restore failed: $e');
      if (!ref.mounted) return;
      state = state.copyWith(
        isAuthenticating: false,
        isRestoring: false,
        errorMessage: 'restore_failed',
      );
    }
  }

  void _startMoMoCountdown() {
    _stopMoMoCountdown();
    final total = momoChargeWaitTimeout.inSeconds;
    state = state.copyWith(purchaseSecondsLeft: total);
    _momoCountdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ref.mounted) {
        _stopMoMoCountdown();
        return;
      }
      final current = state.purchaseSecondsLeft;
      if (current == null) {
        _stopMoMoCountdown();
        return;
      }
      final next = current - 1;
      if (next <= 0) {
        state = state.copyWith(purchaseSecondsLeft: 0);
        _momoCountdown?.cancel();
        _momoCountdown = null;
      } else {
        state = state.copyWith(purchaseSecondsLeft: next);
      }
    });
  }

  void _stopMoMoCountdown() {
    _momoCountdown?.cancel();
    _momoCountdown = null;
  }

  void _handlePortUpdate(PaymentPortUpdate update) {
    if (!ref.mounted) return;
    switch (update.status) {
      case PaymentPortStatus.pending:
        _awaitingPendingPurchase = true;
        state = state.copyWith(
          isPurchasing: true,
          momoWaitPhase: update.momoWaitPhase ?? state.momoWaitPhase,
          clearError: true,
        );
      case PaymentPortStatus.succeeded:
        _awaitingPendingPurchase = false;
        _stopMoMoCountdown();
        state = state.copyWith(
          hasPremiumAccess: true,
          localAccessResolved: true,
          isPurchasing: false,
          isRestoring: false,
          clearError: true,
          clearPurchaseSecondsLeft: true,
          clearMomoWaitPhase: true,
        );
      case PaymentPortStatus.failed:
        _awaitingPendingPurchase = false;
        _stopMoMoCountdown();
        state = state.copyWith(
          isPurchasing: false,
          isRestoring: false,
          errorMessage: update.errorCode ?? 'purchase_failed',
          clearPurchaseSecondsLeft: true,
          clearMomoWaitPhase: true,
        );
      case PaymentPortStatus.canceled:
        _awaitingPendingPurchase = false;
        _stopMoMoCountdown();
        _stopPurchaseSpinner();
    }
  }

  void _onAppResumed() {
    if (!ref.mounted) return;
    final port = _port;
    if (port != null && !state.hasPremiumAccess) {
      // Returning from USSD / Mobile Money prompt or background: re-attach to
      // any pending charge and quietly check entitlements when idle.
      unawaited(
        port.resumePending().catchError((Object e, StackTrace st) {
          CrashlyticsService.recordNonFatal('purchase.resumeOnAppResume.error', e, st);
        }),
      );
      if (!state.isBusy &&
          !port.usesStoreSheet &&
          port.purchaseActionsEnabledNow) {
        unawaited(
          port.restore(silent: true).catchError((Object e, StackTrace st) {
            CrashlyticsService.recordNonFatal('purchase.restoreOnAppResume.error', e, st);
          }),
        );
      }
    }
    // Store sheets (Play/App Store) can dismiss without firing canceled; MoMo
    // uses an in-app sheet that must not clear `isPurchasing` on app switch.
    if (port == null || !port.usesStoreSheet) return;
    if (!state.isPurchasing || _awaitingPendingPurchase) return;
    final token = ++_resumeClearToken;
    unawaited(_clearPurchasingAfterResume(token));
  }

  Future<void> _clearPurchasingAfterResume(int token) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!ref.mounted || token != _resumeClearToken) return;
    if (_awaitingPendingPurchase || state.hasPremiumAccess) return;
    if (state.isPurchasing) {
      _stopPurchaseSpinner();
    }
  }

  void _stopPurchaseSpinner({String? errorMessage}) {
    if (!ref.mounted) return;
    if (!state.isPurchasing &&
        !state.isRestoring &&
        !state.isAuthenticating &&
        errorMessage == null) {
      return;
    }
    _stopMoMoCountdown();
    state = state.copyWith(
      isAuthenticating: false,
      isPurchasing: false,
      isRestoring: false,
      errorMessage: errorMessage,
      clearError: errorMessage == null,
      clearPurchaseSecondsLeft: true,
      clearMomoWaitPhase: true,
    );
  }
}

final purchaseProvider = NotifierProvider<PurchaseNotifier, PurchaseState>(
  PurchaseNotifier.new,
);

final hasPremiumAccessProvider = Provider<bool>((ref) {
  return ref.watch(purchaseProvider.select((s) => s.hasPremiumAccess));
});

/// Formats remaining seconds as `m:ss` (e.g. `1:30`, `0:05`).
String formatPurchaseCountdown(int secondsLeft) {
  final clamped = secondsLeft < 0 ? 0 : secondsLeft;
  final minutes = clamped ~/ 60;
  final seconds = clamped % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
