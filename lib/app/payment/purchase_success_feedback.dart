import 'package:aog_hymns_app/app/payment/payment_provider.dart';

/// Which post-unlock dialog to show after an in-session buy or restore.
enum PurchaseSuccessFeedbackKind { purchase, restore }

/// Returns the feedback kind when premium was just unlocked in this session.
PurchaseSuccessFeedbackKind? purchaseSuccessFeedbackKind(
  PurchaseState? previous,
  PurchaseState next,
) {
  if (!next.hasPremiumAccess || previous?.hasPremiumAccess == true) {
    return null;
  }
  if (previous?.isPurchasing == true) {
    return PurchaseSuccessFeedbackKind.purchase;
  }
  if (previous?.isRestoring == true) {
    return PurchaseSuccessFeedbackKind.restore;
  }
  return null;
}

/// True when any in-session purchase or restore success feedback applies.
bool shouldShowPurchaseSuccessFeedback(
  PurchaseState? previous,
  PurchaseState next,
) {
  return purchaseSuccessFeedbackKind(previous, next) != null;
}
