import 'package:aog_hymns_app/app/payment/momo_wait_phase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final chargeCreated = DateTime.utc(2026, 9, 1, 12);

  test('awaiting USSD phase during first 45 seconds', () {
    expect(
      resolveMoMoWaitPhase(
        chargeCreatedAt: chargeCreated,
        now: chargeCreated.add(const Duration(seconds: 30)),
      ),
      MoMoWaitPhase.awaitingUssd,
    );
  });

  test('verifying phase after USSD window', () {
    expect(
      resolveMoMoWaitPhase(
        chargeCreatedAt: chargeCreated,
        now: chargeCreated.add(const Duration(seconds: 45)),
      ),
      MoMoWaitPhase.verifying,
    );
  });
}
