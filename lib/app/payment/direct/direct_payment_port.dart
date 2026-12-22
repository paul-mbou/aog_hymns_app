import 'dart:async';

import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_auth_panel.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_google_auth.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_momo_sheet.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_payments_client.dart';
import 'package:aog_hymns_app/app/payment/direct/payment_api_log.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

/// Payunit-backed unlock via our Cloud Functions. Imported only from main_direct.
class DirectPaymentPort implements PaymentPort {
  DirectPaymentPort({required this._entitlements, DirectPaymentsClient? client})
    : _client = client ?? DirectPaymentsClient() {
    _lastUid = _client.currentUser?.uid;
    CrashlyticsService.setUserId(_lastUid);
    try {
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        final nextUid = user?.uid;
        if (nextUid != _lastUid) {
          _lastUid = nextUid;
          _client.resetSession();
          CrashlyticsService.setUserId(nextUid);
        }
      });
    } catch (_) {
      // Tests without initialized FirebaseAuth.
    }
  }

  final LocalEntitlements _entitlements;
  final DirectPaymentsClient _client;
  final DirectGoogleAuth _googleAuth = DirectGoogleAuth();
  StreamSubscription<User?>? _authSub;
  String? _lastUid;
  void Function(PaymentPortUpdate update)? _onUpdate;

  @override
  bool get usesStoreSheet => false;

  @override
  bool get requiresAuthForPurchase => true;

  @override
  bool get purchaseActionsEnabledNow => _client.currentUser != null;

  @override
  Future<bool> ensureAuthenticated(BuildContext context) async {
    if (purchaseActionsEnabledNow) {
      CrashlyticsService.setUserId(_client.currentUser?.uid);
      return true;
    }
    try {
      await _googleAuth.signInWithGoogle();
      CrashlyticsService.setUserId(_client.currentUser?.uid);
      return purchaseActionsEnabledNow;
    } on DirectGoogleAuthCanceled {
      return false;
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.googleAuth.failed', e, st);
      throw StateError('direct_auth_failed');
    }
  }

  @override
  Stream<bool> get purchaseActionsEnabled =>
      FirebaseAuth.instance.authStateChanges().map((user) => user != null);

  @override
  Future<bool> get isAvailable async => true;

  @override
  Future<bool> get hasLocalPurchase => _entitlements.isPurchased();

  @override
  Future<String?> fetchFormattedPrice() => _client.fetchFormattedPrice();

  @override
  Future<MoMoPurchaseDetails?> collectMoMoDetails(BuildContext context) async {
    final price = await fetchFormattedPrice();
    if (!context.mounted) return null;
    return showDirectMoMoSheet(context, client: _client, formattedPrice: price);
  }

  @override
  Future<void> buy({MoMoPurchaseDetails? momo}) async {
    if (momo == null) {
      throw StateError('momo_details_required');
    }
    _emit(const PaymentPortUpdate(status: PaymentPortStatus.pending));
    try {
      await _client.chargeAndWait(
        momo: momo,
        onPhaseChanged: (phase) {
          _emit(
            PaymentPortUpdate(
              status: PaymentPortStatus.pending,
              momoWaitPhase: phase,
            ),
          );
        },
        onUnlocked: _handleUnlocked,
      );
    } on DirectPaymentsException catch (e, st) {
      paymentApiLog.recordFailure('payment.buy.exception', e, st, {
        'code': e.code,
      });
      _emit(
        PaymentPortUpdate(status: PaymentPortStatus.failed, errorCode: e.code),
      );
      throw StateError(e.code);
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.buy.unexpected', e, st);
      _emit(
        const PaymentPortUpdate(
          status: PaymentPortStatus.failed,
          errorCode: 'purchase_failed',
        ),
      );
      rethrow;
    }
  }

  @override
  Future<void> resumePending() =>
      _client.resumePendingPayment(onUnlocked: _handleUnlocked);

  @override
  Future<void> restore({bool silent = false}) async {
    try {
      final ok = await _client.restore(onUnlocked: _handleUnlocked);
      if (ok) {
        await _handleUnlocked();
      }
    } on DirectPaymentsException catch (e, st) {
      if (silent) {
        paymentApiLog.warn('payment.restore.silentSkipped', {'code': e.code});
        return;
      }
      paymentApiLog.recordFailure('payment.restore.exception', e, st, {
        'code': e.code,
      });
      _emit(
        PaymentPortUpdate(status: PaymentPortStatus.failed, errorCode: e.code),
      );
    } catch (e, st) {
      if (silent) {
        paymentApiLog.warn('payment.restore.silentOffline', {
          'error': e.runtimeType.toString(),
        });
        return;
      }
      paymentApiLog.recordFailure('payment.restore.unexpected', e, st);
      _emit(
        const PaymentPortUpdate(
          status: PaymentPortStatus.failed,
          errorCode: 'restore_failed',
        ),
      );
    }
  }

  @override
  void listen(void Function(PaymentPortUpdate update) onUpdate) {
    _onUpdate = onUpdate;
  }

  @override
  void dispose() {
    _onUpdate = null;
    _authSub?.cancel();
    _client.dispose();
  }

  @override
  Widget? unlockExtras(BuildContext context) {
    return const DirectAuthPanel();
  }

  Future<void> _handleUnlocked() async {
    await _entitlements.markPurchased();
    _emit(const PaymentPortUpdate(status: PaymentPortStatus.succeeded));
  }

  void _emit(PaymentPortUpdate update) => _onUpdate?.call(update);
}
