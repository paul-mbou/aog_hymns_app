import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:aog_hymns_app/core/utils/iap_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localEntitlementsProvider = Provider<LocalEntitlements>((ref) {
  return LocalEntitlements();
});

/// Keychain / Keystore-backed unlock + trial clock, resilient to Android
/// Keystore corruption (`BadPaddingException` / `AEADBadTagException`) and
/// gated one-time migration from legacy SharedPreferences keys.
class LocalEntitlements {
  LocalEntitlements({FlutterSecureStorage? storage, SharedPreferences? prefs})
    : _storage = storage ?? defaultSecureStorage,
      _prefsOverride = prefs;

  static const FlutterSecureStorage defaultSecureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _paidValue = '1';
  static const String _migratedSentinelKey = 'entitlement_migrated_v1';
  static const String _fallbackPaidKey = 'entitlement_fallback_paid_v1';

  final FlutterSecureStorage _storage;
  final SharedPreferences? _prefsOverride;

  Future<SharedPreferences> _prefs() async =>
      _prefsOverride ?? SharedPreferences.getInstance();

  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('entitlements.keystore.readError', e, st, {
        'key': key,
      });
      await _safeDelete(key);
      return null;
    }
  }

  Future<bool> _safeWrite(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
      return true;
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('entitlements.keystore.writeError', e, st, {
        'key': key,
      });
      return false;
    }
  }

  Future<void> _safeDelete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Ignore cleanup error on corrupted keystore.
    }
  }

  Future<bool> isPurchased() async {
    await _migratePurchaseIfNeeded();
    final secure = await _safeRead(IapConfig.purchaseStatusKey);
    if (secure == _paidValue) return true;
    // Fallback only used if Keystore write previously failed on a broken ROM.
    final prefs = await _prefs();
    return prefs.getBool(_fallbackPaidKey) == true;
  }

  Future<void> markPurchased() async {
    final saved = await _safeWrite(IapConfig.purchaseStatusKey, _paidValue);
    final prefs = await _prefs();
    await prefs.remove(IapConfig.purchaseStatusKey);
    await prefs.setBool(_migratedSentinelKey, true);
    if (!saved) {
      await prefs.setBool(_fallbackPaidKey, true);
    } else {
      await prefs.remove(_fallbackPaidKey);
    }
  }

  Future<void> clearPurchase() async {
    await _safeDelete(IapConfig.purchaseStatusKey);
    final prefs = await _prefs();
    await prefs.remove(IapConfig.purchaseStatusKey);
    await prefs.remove(_fallbackPaidKey);
  }

  Future<DateTime?> trialStartedAt() async {
    await _migrateTrialIfNeeded();
    final raw = await _safeRead(IapConfig.trialStartedAtKey);
    if (raw == null || raw.isEmpty) return null;
    final ms = int.tryParse(raw);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Starts the temporary-access clock once. Idempotent.
  Future<void> ensureTrialStarted({DateTime? now}) async {
    await _migrateTrialIfNeeded();
    if (await _safeRead(IapConfig.trialStartedAtKey) != null) return;
    final ms = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await _safeWrite(IapConfig.trialStartedAtKey, '$ms');
  }

  Future<void> _migratePurchaseIfNeeded() async {
    final prefs = await _prefs();
    if (await _safeRead(IapConfig.purchaseStatusKey) != null) {
      await prefs.remove(IapConfig.purchaseStatusKey);
      await prefs.setBool(_migratedSentinelKey, true);
      return;
    }
    // One-time migration sentinel: once migrated, never re-promote plaintext prefs.
    if (prefs.getBool(_migratedSentinelKey) == true) {
      if (prefs.containsKey(IapConfig.purchaseStatusKey)) {
        await prefs.remove(IapConfig.purchaseStatusKey);
      }
      return;
    }
    if (prefs.getBool(IapConfig.purchaseStatusKey) == true) {
      final saved = await _safeWrite(IapConfig.purchaseStatusKey, _paidValue);
      if (!saved) {
        await prefs.setBool(_fallbackPaidKey, true);
      }
    }
    await prefs.remove(IapConfig.purchaseStatusKey);
    await prefs.setBool(_migratedSentinelKey, true);
  }

  Future<void> _migrateTrialIfNeeded() async {
    final prefs = await _prefs();
    if (await _safeRead(IapConfig.trialStartedAtKey) != null) {
      await prefs.remove(IapConfig.trialStartedAtKey);
      return;
    }
    final ms = prefs.getInt(IapConfig.trialStartedAtKey);
    if (ms != null) {
      await _safeWrite(IapConfig.trialStartedAtKey, '$ms');
    }
    await prefs.remove(IapConfig.trialStartedAtKey);
  }
}
