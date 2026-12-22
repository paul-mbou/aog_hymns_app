// Flavor-agnostic payment API. Play and direct adapters live in sibling
// folders and are imported only from their entrypoints.
import 'dart:async';

import 'package:aog_hymns_app/app/payment/momo_wait_phase.dart';
import 'package:flutter/widgets.dart';

/// Max wait for the user to confirm Mobile Money on their phone.
const Duration momoChargeWaitTimeout = Duration(seconds: 180);

/// Interval between payment status polls while waiting for MoMo.
const Duration momoChargePollInterval = Duration(seconds: 5);

/// Mobile Money input collected in-app (direct flavor → server-side charge).
class MoMoPurchaseDetails {
  const MoMoPurchaseDetails({required this.gateway, required this.phoneNumber});

  final String gateway;
  final String phoneNumber;
}

abstract class PaymentPort {
  /// True when unlock uses a store sheet (Play / App Store).
  bool get usesStoreSheet;

  Future<bool> get isAvailable;

  Future<bool> get hasLocalPurchase;

  Future<String?> fetchFormattedPrice();

  Future<void> buy({MoMoPurchaseDetails? momo});

  /// Direct MoMo: pick operator + phone before [buy]. Play returns null.
  Future<MoMoPurchaseDetails?> collectMoMoDetails(BuildContext context) async =>
      null;

  Future<void> restore({bool silent = false});

  /// Re-attach to any interrupted in-flight charge (direct MoMo). Play: no-op.
  Future<void> resumePending() async {}

  void listen(void Function(PaymentPortUpdate update) onUpdate);

  void dispose();

  /// Auth / extra controls. Play leaves this null.
  Widget? unlockExtras(BuildContext context) => null;

  /// Direct MoMo: purchase and restore require Google Sign-In first.
  bool get requiresAuthForPurchase => false;

  /// Ensures the user is signed in before purchase (direct flavor). Play: no-op.
  Future<bool> ensureAuthenticated(BuildContext context) async => true;

  /// Whether [buy] / [restore] may run right now (e.g. signed in).
  bool get purchaseActionsEnabledNow => true;

  /// Reactive auth gate for unlock UI.
  Stream<bool> get purchaseActionsEnabled => Stream.value(true);
}

enum PaymentPortStatus { pending, succeeded, failed, canceled }

class PaymentPortUpdate {
  const PaymentPortUpdate({
    required this.status,
    this.errorCode,
    this.momoWaitPhase,
  });

  final PaymentPortStatus status;
  final String? errorCode;
  final MoMoWaitPhase? momoWaitPhase;
}
