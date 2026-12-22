/// UX phases while waiting for a direct Mobile Money charge to complete.
enum MoMoWaitPhase {
  /// POST /payments/charges in flight.
  initiating,

  /// User should see USSD / MoMo prompt and enter PIN.
  awaitingUssd,

  /// Charge sent; confirming with operator / Payunit.
  verifying,
}

/// How long we show the USSD prompt message before switching to verifying.
const Duration momoUssdPromptPhase = Duration(seconds: 45);

/// Resolves the wait phase from charge timing (no exact USSD signal from APIs).
MoMoWaitPhase resolveMoMoWaitPhase({
  required DateTime chargeCreatedAt,
  required DateTime now,
}) {
  if (now.difference(chargeCreatedAt) >= momoUssdPromptPhase) {
    return MoMoWaitPhase.verifying;
  }
  return MoMoWaitPhase.awaitingUssd;
}
