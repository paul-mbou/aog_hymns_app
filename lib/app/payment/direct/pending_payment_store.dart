import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Backend payment document IDs (`idem_<uid>_<key>`, `pay_<hex>`, UUIDs).
bool isSafePaymentId(String paymentId) {
  if (paymentId.isEmpty || paymentId.length > 200) return false;
  return RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(paymentId);
}

/// Local reminder of an in-flight Mobile Money charge that may still settle
/// after checkout leaves, the app backgrounds for USSD, or Android kills the process.
class PendingDirectPayment {
  const PendingDirectPayment({
    required this.paymentId,
    required this.idempotencyKey,
    required this.startedAtMs,
    this.uid,
    this.gateway,
  });

  final String paymentId;
  final String idempotencyKey;
  final int startedAtMs;
  final String? uid;
  final String? gateway;

  String toJson() => jsonEncode({
    'paymentId': paymentId,
    'idempotencyKey': idempotencyKey,
    'startedAtMs': startedAtMs,
    if (uid != null && uid!.isNotEmpty) 'uid': uid,
    if (gateway != null && gateway!.isNotEmpty) 'gateway': gateway,
  });

  static PendingDirectPayment? fromJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final paymentId = '${decoded['paymentId'] ?? ''}'.trim();
      final idempotencyKey = '${decoded['idempotencyKey'] ?? ''}'.trim();
      final rawStarted = decoded['startedAtMs'];
      final startedAtMs = rawStarted is int
          ? rawStarted
          : int.tryParse('$rawStarted');
      if (!isSafePaymentId(paymentId) ||
          idempotencyKey.isEmpty ||
          startedAtMs == null) {
        return null;
      }
      final uidRaw = decoded['uid'];
      final uid = uidRaw is String && uidRaw.trim().isNotEmpty
          ? uidRaw.trim()
          : null;
      final gatewayRaw = decoded['gateway'];
      final gateway = gatewayRaw is String && gatewayRaw.trim().isNotEmpty
          ? gatewayRaw.trim()
          : null;
      return PendingDirectPayment(
        paymentId: paymentId,
        idempotencyKey: idempotencyKey,
        startedAtMs: startedAtMs,
        uid: uid,
        gateway: gateway,
      );
    } catch (_) {
      return null;
    }
  }
}

abstract class PendingPaymentStore {
  Future<PendingDirectPayment?> read();
  Future<void> write(PendingDirectPayment? pending);
}

class PrefsPendingPaymentStore implements PendingPaymentStore {
  PrefsPendingPaymentStore({SharedPreferences? prefs}) : _prefsOverride = prefs;

  static const _key = 'pending_direct_payment_v1';

  final SharedPreferences? _prefsOverride;

  Future<SharedPreferences> _instance() async =>
      _prefsOverride ?? SharedPreferences.getInstance();

  @override
  Future<PendingDirectPayment?> read() async {
    final prefs = await _instance();
    return PendingDirectPayment.fromJson(prefs.getString(_key));
  }

  @override
  Future<void> write(PendingDirectPayment? pending) async {
    final prefs = await _instance();
    if (pending == null) {
      await prefs.remove(_key);
      return;
    }
    // Single atomic write so an OS kill cannot leave a half-saved record.
    await prefs.setString(_key, pending.toJson());
  }
}

class MemoryPendingPaymentStore implements PendingPaymentStore {
  PendingDirectPayment? current;

  @override
  Future<PendingDirectPayment?> read() async => current;

  @override
  Future<void> write(PendingDirectPayment? pending) async {
    current = pending;
  }
}
