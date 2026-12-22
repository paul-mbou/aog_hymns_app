import 'dart:async';

import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/app/payment/iap_service.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:aog_hymns_app/app/payment/play/play_purchase_verifier.dart';
import 'package:aog_hymns_app/app/payment/purchase_update.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:aog_hymns_app/core/utils/iap_config.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Google Play / App Store adapter. Imported only from [main_play.dart].
class PlayPaymentPort implements PaymentPort {
  PlayPaymentPort(
    LocalEntitlements entitlements, {
    PlayPurchaseVerifier? verifier,
  }) : _iap = IapService(entitlements),
       _verifier = verifier ?? PlayPurchaseVerifier();

  final IapService _iap;
  final PlayPurchaseVerifier _verifier;
  ProductDetails? _product;
  bool _disposed = false;

  @override
  bool get usesStoreSheet => true;

  @override
  bool get requiresAuthForPurchase => false;

  @override
  bool get purchaseActionsEnabledNow => true;

  @override
  Stream<bool> get purchaseActionsEnabled => Stream.value(true);

  @override
  Future<bool> get isAvailable => _iap.isStoreAvailable;

  @override
  Future<bool> get hasLocalPurchase => _iap.hasLocalPurchase;

  @override
  Future<String?> fetchFormattedPrice() async {
    _product = await _iap.fetchProduct();
    return _product?.price;
  }

  @override
  Future<MoMoPurchaseDetails?> collectMoMoDetails(BuildContext context) async =>
      null;

  @override
  Future<void> buy({MoMoPurchaseDetails? momo}) async {
    final product = _product;
    if (product == null) {
      throw StateError('product_not_found');
    }
    final started = await _iap.buy(product);
    if (!started) {
      throw StateError('purchase_start_failed');
    }
  }

  @override
  Future<void> restore({bool silent = false}) async {
    try {
      await _iap.restorePurchases();
    } catch (e, st) {
      if (silent) {
        CrashlyticsService.logBreadcrumb('play.restore.silentSkipped');
        return;
      }
      CrashlyticsService.recordNonFatal('play.restore.error', e, st);
      rethrow;
    }
  }

  @override
  Future<void> resumePending() async {}

  @override
  void listen(void Function(PaymentPortUpdate update) onUpdate) {
    void emit(PaymentPortUpdate update) {
      if (!_disposed) onUpdate(update);
    }

    _iap.listenPurchases(
      (purchase) {
        const inFlight = true;
        if (!purchaseUpdateApplies(
          productId: purchase.productID,
          expectedProductId: IapConfig.premiumProductId,
          purchaseInFlight: inFlight,
        )) {
          return;
        }
        switch (purchase.status) {
          case PurchaseStatus.pending:
            emit(const PaymentPortUpdate(status: PaymentPortStatus.pending));
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            if (purchase.productID != IapConfig.premiumProductId) return;
            unawaited(() async {
              try {
                final verdict = await _verifier.verify(purchase);
                if (_disposed) return;
                if (verdict == PlayVerification.pending) {
                  CrashlyticsService.logBreadcrumb('play.verify.pending');
                  emit(
                    const PaymentPortUpdate(status: PaymentPortStatus.pending),
                  );
                  return;
                }
                if (verdict == PlayVerification.invalid) {
                  CrashlyticsService.logBreadcrumb('play.verify.invalid');
                  emit(
                    const PaymentPortUpdate(
                      status: PaymentPortStatus.failed,
                      errorCode: 'purchase_failed',
                    ),
                  );
                  return;
                }
                await _iap.markPurchased();
                if (purchase.pendingCompletePurchase) {
                  try {
                    await _iap.completePurchase(purchase);
                  } catch (e, st) {
                    // Purchase is already persisted locally; Play will re-deliver
                    // unacknowledged purchases on next launch so never fail the UI.
                    CrashlyticsService.recordNonFatal(
                      'play.completeAfterUnlock.error',
                      e,
                      st,
                    );
                  }
                }
                emit(
                  const PaymentPortUpdate(status: PaymentPortStatus.succeeded),
                );
              } catch (e, st) {
                CrashlyticsService.recordNonFatal(
                  'play.purchase.fulfillError',
                  e,
                  st,
                );
                emit(
                  const PaymentPortUpdate(
                    status: PaymentPortStatus.failed,
                    errorCode: 'purchase_failed',
                  ),
                );
              }
            }());
          case PurchaseStatus.error:
            if (purchase.pendingCompletePurchase &&
                purchase.productID == IapConfig.premiumProductId) {
              unawaited(
                _iap.completePurchase(purchase).catchError((
                  Object e,
                  StackTrace st,
                ) {
                  CrashlyticsService.recordNonFatal(
                    'play.completeError',
                    e,
                    st,
                  );
                }),
              );
            }
            if (isAlreadyOwnedError(purchase.error)) {
              unawaited(
                _iap.restorePurchases().catchError((Object e, StackTrace st) {
                  CrashlyticsService.recordNonFatal(
                    'play.alreadyOwnedRestore.error',
                    e,
                    st,
                  );
                  emit(
                    const PaymentPortUpdate(
                      status: PaymentPortStatus.failed,
                      errorCode: 'restore_failed',
                    ),
                  );
                }),
              );
              return;
            }
            CrashlyticsService.logBreadcrumb('play.purchase.error', {
              'code': purchase.error?.code,
            });
            emit(
              const PaymentPortUpdate(
                status: PaymentPortStatus.failed,
                errorCode: 'purchase_failed',
              ),
            );
          case PurchaseStatus.canceled:
            emit(const PaymentPortUpdate(status: PaymentPortStatus.canceled));
        }
      },
      onError: (Object error) {
        CrashlyticsService.recordNonFatal('play.stream.error', error);
        emit(
          const PaymentPortUpdate(
            status: PaymentPortStatus.failed,
            errorCode: 'purchase_failed',
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _iap.dispose();
    _verifier.dispose();
  }

  @override
  Future<bool> ensureAuthenticated(BuildContext context) async => true;

  @override
  Widget? unlockExtras(BuildContext context) => null;
}
