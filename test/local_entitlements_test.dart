import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/core/utils/iap_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, String> vault;
  late LocalEntitlements entitlements;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    vault = {};
    FlutterSecureStorage.setMockInitialValues(vault);
    entitlements = LocalEntitlements(
      storage: const FlutterSecureStorage(),
      prefs: await SharedPreferences.getInstance(),
    );
  });

  test('markPurchased writes only to secure storage', () async {
    await entitlements.markPurchased();
    expect(await entitlements.isPurchased(), isTrue);
    expect(vault[IapConfig.purchaseStatusKey], '1');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(IapConfig.purchaseStatusKey), isNull);
  });

  test('migrates paid flag from SharedPreferences then removes it', () async {
    SharedPreferences.setMockInitialValues({IapConfig.purchaseStatusKey: true});
    entitlements = LocalEntitlements(
      storage: const FlutterSecureStorage(),
      prefs: await SharedPreferences.getInstance(),
    );

    expect(await entitlements.isPurchased(), isTrue);
    expect(vault[IapConfig.purchaseStatusKey], '1');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(IapConfig.purchaseStatusKey), isFalse);
  });

  test('migrates trial start from SharedPreferences', () async {
    const started = 1700000000000;
    SharedPreferences.setMockInitialValues({
      IapConfig.trialStartedAtKey: started,
    });
    entitlements = LocalEntitlements(
      storage: const FlutterSecureStorage(),
      prefs: await SharedPreferences.getInstance(),
    );

    expect(
      await entitlements.trialStartedAt(),
      DateTime.fromMillisecondsSinceEpoch(started),
    );
    expect(vault[IapConfig.trialStartedAtKey], '$started');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(IapConfig.trialStartedAtKey), isFalse);
  });

  test('ensureTrialStarted is idempotent', () async {
    final t0 = DateTime.utc(2026, 8, 15);
    await entitlements.ensureTrialStarted(now: t0);
    await entitlements.ensureTrialStarted(
      now: t0.add(const Duration(hours: 10)),
    );
    expect(
      (await entitlements.trialStartedAt())?.millisecondsSinceEpoch,
      t0.millisecondsSinceEpoch,
    );
  });
}
