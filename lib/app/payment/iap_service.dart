import 'dart:async';

import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/core/utils/iap_config.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Wraps the platform in-app purchase APIs and local unlock persistence.
class IapService {
  IapService(this._entitlements);

  final LocalEntitlements _entitlements;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  Future<bool> get isStoreAvailable => _iap.isAvailable();

  Future<bool> get hasLocalPurchase => _entitlements.isPurchased();

  Future<void> markPurchased() => _entitlements.markPurchased();

  Future<void> clearLocalPurchase() => _entitlements.clearPurchase();

  Future<ProductDetails?> fetchProduct() async {
    final response = await _iap.queryProductDetails(IapConfig.productIds);
    if (response.error != null) {
      throw StateError('product_load_failed: ${response.error!.message}');
    }
    if (response.productDetails.isEmpty) return null;
    return response.productDetails.first;
  }

  Future<bool> buy(ProductDetails product) {
    final purchaseParam = PurchaseParam(productDetails: product);
    return _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() => _iap.restorePurchases();

  void listenPurchases(
    void Function(PurchaseDetails purchase) onUpdate, {
    void Function(Object error)? onError,
  }) {
    _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen((purchases) {
      for (final purchase in purchases) {
        onUpdate(purchase);
      }
    }, onError: (Object error) => onError?.call(error));
  }

  Future<void> completePurchase(PurchaseDetails purchase) =>
      _iap.completePurchase(purchase);

  void dispose() => _subscription?.cancel();
}
