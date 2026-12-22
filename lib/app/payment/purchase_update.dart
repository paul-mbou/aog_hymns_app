import 'package:in_app_purchase/in_app_purchase.dart';

/// Play Billing often emits cancel/error updates with an empty [productID].
/// Those still belong to the in-flight unlock if a buy/restore is running.
bool purchaseUpdateApplies({
  required String productId,
  required String expectedProductId,
  required bool purchaseInFlight,
}) {
  if (productId == expectedProductId) return true;
  return productId.isEmpty && purchaseInFlight;
}

bool isAlreadyOwnedError(IAPError? error) {
  if (error == null) return false;
  final haystack = '${error.code} ${error.message} ${error.details}'
      .toLowerCase()
      .replaceAll('_', '')
      .replaceAll('-', '')
      .replaceAll('.', '');
  return haystack.contains('itemalreadyowned') ||
      haystack.contains('alreadyowned');
}
