import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/app/payment/direct/payment_api_log.dart';
import 'package:aog_hymns_app/app/payment/direct/pending_payment_store.dart';
import 'package:aog_hymns_app/app/payment/momo_wait_phase.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:aog_hymns_app/core/utils/iap_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DirectPaymentsException implements Exception {
  DirectPaymentsException(this.code, {this.detail});
  final String code;
  final String? detail;

  @override
  String toString() => detail == null ? code : '$code: $detail';
}

class MoMoProvider {
  const MoMoProvider({
    required this.shortcode,
    required this.name,
    this.logoUrl,
  });

  final String shortcode;
  final String name;
  final String? logoUrl;
}

/// Quiet background settle window after the UI leaves / times out / backgrounds.
const Duration momoBackgroundSettleTimeout = Duration(minutes: 45);

/// Local pending reminders older than this are dropped (server job still runs 7d).
const Duration momoPendingMaxAge = Duration(hours: 48);

/// Consecutive status poll failures before the UI hands off to background settle.
const int momoPollFailureLimit = 3;

/// Maps a terminal non-succeeded payment status to a localized error code.
String directPaymentOutcomeCode(String status) => switch (status) {
  'cancelled' || 'canceled' => 'purchase_cancelled',
  'expired' => 'purchase_timeout',
  _ => 'purchase_failed',
};

/// HTTP client for the provider-neutral payments API (Cloud Functions).
///
/// Survives app backgrounding, USSD switches, OS kills, and flaky networks via:
/// - Atomic pending-payment persistence (`PendingPaymentStore`)
/// - Idempotency key reuse across retries (never double-charges an open attempt)
/// - Fresh Firebase ID tokens on every poll (automatic 401 refresh)
/// - Quiet background settle loop with exponential backoff up to 45 min
class DirectPaymentsClient {
  DirectPaymentsClient({
    http.Client? httpClient,
    FirebaseAuth? auth,
    FlutterSecureStorage? storage,
    PendingPaymentStore? pendingStore,
    Future<String?> Function({bool forceRefresh})? tokenProvider,
    String? Function()? uidProvider,
    Future<String> Function()? deviceIdProvider,
    Duration? pollInterval,
    Duration? waitTimeout,
    Duration? backgroundTimeout,
  }) : _http = httpClient ?? http.Client(),
       _ownsHttp = httpClient == null,
       _authOverride = auth,
       _storage = storage ?? LocalEntitlements.defaultSecureStorage,
       _pendingStore = pendingStore ?? PrefsPendingPaymentStore(),
       _tokenOverride = tokenProvider,
       _uidOverride = uidProvider,
       _deviceIdOverride = deviceIdProvider,
       _pollInterval = pollInterval ?? chargePollInterval,
       _waitTimeout = waitTimeout ?? chargeWaitTimeout,
       _backgroundTimeout = backgroundTimeout ?? momoBackgroundSettleTimeout;

  static const baseUrl = String.fromEnvironment(
    'PAYMENTS_BASE_URL',
    defaultValue:
        'https://us-central1-studio-2294305185-c0b44.cloudfunctions.net/api',
  );

  static const _deviceKey = 'direct_device_id';

  /// Cloud Functions cold start + PSP call can take ~15 s on CM networks.
  static const _requestTimeout = Duration(seconds: 30);

  /// Max time to wait for the user to confirm MoMo on their phone.
  static const chargeWaitTimeout = momoChargeWaitTimeout;

  /// Interval between status polls while waiting for MoMo confirmation.
  static const chargePollInterval = momoChargePollInterval;

  final http.Client _http;
  final bool _ownsHttp;
  final FirebaseAuth? _authOverride;
  final FlutterSecureStorage _storage;
  final PendingPaymentStore _pendingStore;
  final Future<String?> Function({bool forceRefresh})? _tokenOverride;
  final String? Function()? _uidOverride;
  final Future<String> Function()? _deviceIdOverride;
  final Duration _pollInterval;
  final Duration _waitTimeout;
  final Duration _backgroundTimeout;

  bool _disposed = false;
  String? _openPaymentKey;
  Future<void>? _activeChargeFlight;
  Future<void>? _backgroundSettle;
  String? _backgroundPaymentId;

  /// Bumped whenever a new interactive attempt starts so stale background
  /// pollers stop cleanly without racing.
  int _settleEpoch = 0;

  FirebaseAuth get _firebaseAuth => _authOverride ?? FirebaseAuth.instance;

  String? get _currentUid => _uidOverride != null ? _uidOverride() : currentUser?.uid;

  User? get currentUser {
    try {
      return _firebaseAuth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<String> deviceId() async {
    if (_deviceIdOverride != null) return _deviceIdOverride();
    try {
      final existing = await _storage.read(key: _deviceKey);
      if (existing != null && existing.isNotEmpty) return existing;
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.deviceId.keystoreReadError', e, st);
    }
    final prefs = await SharedPreferences.getInstance();
    final fallback = prefs.getString(_deviceKey);
    if (fallback != null && fallback.isNotEmpty) {
      return fallback;
    }
    final id = _randomId();
    try {
      await _storage.write(key: _deviceKey, value: id);
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.deviceId.keystoreWriteError', e, st);
    }
    await prefs.setString(_deviceKey, id);
    paymentApiLog.step('payment.deviceId.created');
    return id;
  }

  /// Cameroon MoMo operators shown when Payunit returns an empty list.
  static const List<MoMoProvider> cameroonMoMoFallback = [
    MoMoProvider(shortcode: 'CM_MTNMOMO', name: 'MTN Mobile Money'),
    MoMoProvider(shortcode: 'CM_ORANGE', name: 'Orange Money'),
  ];

  Future<String?> fetchFormattedPrice() async {
    // Authoritative AOG price is local; never display a shared FGM catalog amount.
    final uri = Uri.parse('$baseUrl/payments/product').replace(
      queryParameters: {'orderId': IapConfig.premiumProductId},
    );
    try {
      final res = await _get(uri);
      if (res.statusCode == 200) {
        final body = _decodeJsonMap(res.body);
        final amount = body?['amountMinor'];
        final formatted = body?['formatted'] as String?;
        if (amount == IapConfig.fixedPriceXaf &&
            formatted != null &&
            formatted.isNotEmpty) {
          return formatted;
        }
      }
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.product.failed', e, st);
    }
    return IapConfig.fixedFormattedPrice;
  }

  Future<List<MoMoProvider>> fetchProviders({String country = 'CM'}) async {
    final token = await _requireToken();
    final uri = Uri.parse('$baseUrl/payments/providers').replace(
      queryParameters: {
        'country': country,
        'orderId': IapConfig.premiumProductId,
      },
    );
    try {
      final res = await _getWithAuthRetry(
        uri,
        token: token,
        includeDeviceId: true,
      );
      if (res.statusCode == 401) {
        throw DirectPaymentsException('auth_required');
      }
      if (res.statusCode != 200) {
        paymentApiLog.warn('payment.providers.httpError', {
          'status': res.statusCode,
        });
        return _providersForCountry(country, const []);
      }
      final body = _decodeJsonMap(res.body);
      final raw = body?['providers'] as List<dynamic>? ?? [];
      final all = raw
          .whereType<Map<String, dynamic>>()
          .map(
            (p) => MoMoProvider(
              shortcode: p['shortcode'] as String? ?? '',
              name: p['name'] as String? ?? '',
              logoUrl: p['logo'] as String?,
            ),
          )
          .where((p) => p.shortcode.isNotEmpty && p.name.isNotEmpty)
          .toList();
      final providers = _providersForCountry(country, all);
      paymentApiLog.step('payment.providers.loaded', {
        'count': providers.length,
      });
      return providers;
    } on DirectPaymentsException {
      rethrow;
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.providers.failed', e, st);
      return _providersForCountry(country, const []);
    }
  }

  List<MoMoProvider> _providersForCountry(
    String country,
    List<MoMoProvider> all,
  ) {
    final upper = country.toUpperCase();
    final filtered = all
        .where((p) => p.shortcode.toUpperCase().startsWith('${upper}_'))
        .toList();
    final providers = filtered.isNotEmpty ? filtered : all;
    if (providers.isNotEmpty) return providers;
    if (upper == 'CM') {
      paymentApiLog.warn('payment.providers.usingCameroonFallback');
      return cameroonMoMoFallback;
    }
    return providers;
  }

  /// One charge at a time. Reuses any open idempotency key so retries after
  /// timeout/network drop never double-charge the buyer.
  Future<void> chargeAndWait({
    required MoMoPurchaseDetails momo,
    required Future<void> Function() onUnlocked,
    void Function(MoMoWaitPhase phase)? onPhaseChanged,
    bool Function()? stillWaiting,
  }) {
    final existing = _activeChargeFlight;
    if (existing != null) {
      paymentApiLog.warn('payment.charge.joinedFlight');
      return existing;
    }

    // Interactive attempt takes ownership; cancel any quiet background poller.
    _settleEpoch++;
    _backgroundSettle = null;
    _backgroundPaymentId = null;

    final flight = _chargeAndWait(
      momo: momo,
      onUnlocked: onUnlocked,
      onPhaseChanged: onPhaseChanged,
      stillWaiting: stillWaiting,
    );
    _activeChargeFlight = flight;
    flight.whenComplete(() {
      if (identical(_activeChargeFlight, flight)) _activeChargeFlight = null;
    }).ignore();
    return flight;
  }

  Future<void> _chargeAndWait({
    required MoMoPurchaseDetails momo,
    required Future<void> Function() onUnlocked,
    void Function(MoMoWaitPhase phase)? onPhaseChanged,
    bool Function()? stillWaiting,
  }) async {
    void setPhase(MoMoWaitPhase phase) => onPhaseChanged?.call(phase);

    final deadline = DateTime.now().add(_waitTimeout);
    setPhase(MoMoWaitPhase.initiating);
    final token = await _requireToken();

    // Reuse an existing pending idempotencyKey ONLY if it belongs to this user.
    final uid = _currentUid;
    if (_openPaymentKey == null) {
      final stored = await _pendingStore.read();
      if (stored != null &&
          !_isPendingExpired(stored) &&
          _matchesCurrentUser(stored, uid)) {
        _openPaymentKey = stored.idempotencyKey;
      }
    }
    final idempotencyKey = _openPaymentKey ?? _randomId();
    _openPaymentKey = idempotencyKey;

    final chargeBody = {
      'orderId': IapConfig.premiumProductId,
      'amount': IapConfig.fixedPriceXaf,
      'country': 'CM',
      'method': 'mobile_money',
      'idempotencyKey': idempotencyKey,
      'gateway': momo.gateway,
      'phoneNumber': momo.phoneNumber,
    };

    paymentApiLog.step('payment.charge.start', {
      'gateway': momo.gateway,
      'phone': maskPhoneForLog(momo.phoneNumber),
      'timeoutS': _waitTimeout.inSeconds,
    });

    final http.Response res;
    try {
      res = await _postWithAuthRetry(
        Uri.parse('$baseUrl/payments/charges'),
        token: token,
        body: chargeBody,
      );
    } on TimeoutException catch (e, st) {
      paymentApiLog.recordFailure('payment.charge.timeout', e, st);
      throw DirectPaymentsException('payment_unreachable', detail: 'timeout');
    } catch (e, st) {
      if (e is DirectPaymentsException) rethrow;
      paymentApiLog.recordFailure('payment.charge.networkError', e, st);
      throw DirectPaymentsException('payment_unreachable', detail: '$e');
    }

    if (res.statusCode == 409) {
      paymentApiLog.step('payment.charge.alreadyPremium');
      await _clearPendingAndKey(idempotencyKey);
      await onUnlocked();
      return;
    }
    if (res.statusCode == 401) {
      throw DirectPaymentsException('auth_required');
    }
    if (res.statusCode == 403) {
      paymentApiLog.warn('payment.charge.deviceLimit');
      throw DirectPaymentsException('device_limit');
    }
    if (res.statusCode == 400) {
      final code = _parseApiError(res.body) ?? 'purchase_start_failed';
      paymentApiLog.warn('payment.charge.rejected400', {'code': code});
      // Input validation failure means no charge was sent — safe to drop key.
      if (_openPaymentKey == idempotencyKey) _openPaymentKey = null;
      throw DirectPaymentsException(code);
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      paymentApiLog.recordFailure(
        'payment.charge.httpError',
        DirectPaymentsException('purchase_start_failed'),
        StackTrace.current,
        {'status': res.statusCode},
      );
      throw DirectPaymentsException(
        'purchase_start_failed',
        detail: 'HTTP ${res.statusCode}',
      );
    }

    final decoded = _decodeJsonMap(res.body);
    final paymentId = decoded?['paymentId'] as String?;
    final initialStatus = (decoded?['status'] as String?) ?? 'awaiting_user';
    if (paymentId == null || !isSafePaymentId(paymentId)) {
      throw DirectPaymentsException(
        'purchase_failed',
        detail: 'invalid paymentId',
      );
    }

    // Persist immediately so app kill / USSD switch / crash never loses this charge.
    await _pendingStore.write(
      PendingDirectPayment(
        paymentId: paymentId,
        idempotencyKey: idempotencyKey,
        startedAtMs: DateTime.now().millisecondsSinceEpoch,
        uid: uid,
        gateway: momo.gateway,
      ),
    );
    paymentApiLog.step('payment.charge.created', {
      'paymentId': paymentId,
      'status': initialStatus,
    });

    if (initialStatus == 'succeeded') {
      await _clearPendingAndKey(idempotencyKey);
      await onUnlocked();
      return;
    }
    if (_isFailedTerminal(initialStatus)) {
      await _clearPendingAndKey(idempotencyKey);
      throw DirectPaymentsException(directPaymentOutcomeCode(initialStatus));
    }

    final chargeCreatedAt = DateTime.now();
    setPhase(MoMoWaitPhase.awaitingUssd);
    MoMoWaitPhase lastPhase = MoMoWaitPhase.awaitingUssd;

    var poll = 0;
    var consecutiveFailures = 0;

    while (true) {
      if (_disposed || (stillWaiting != null && !stillWaiting())) {
        paymentApiLog.warn('payment.poll.abandoned', {'paymentId': paymentId});
        _queueBackgroundSettle(
          paymentId: paymentId,
          idempotencyKey: idempotencyKey,
          onUnlocked: onUnlocked,
        );
        return;
      }

      final now = DateTime.now();
      final pollPhase = resolveMoMoWaitPhase(
        chargeCreatedAt: chargeCreatedAt,
        now: now,
      );
      if (pollPhase != lastPhase) {
        lastPhase = pollPhase;
        setPhase(pollPhase);
      }

      final remaining = deadline.difference(now);
      if (remaining <= Duration.zero) {
        paymentApiLog.warn('payment.poll.timeout', {
          'paymentId': paymentId,
          'polls': poll,
        });
        _queueBackgroundSettle(
          paymentId: paymentId,
          idempotencyKey: idempotencyKey,
          onUnlocked: onUnlocked,
        );
        throw DirectPaymentsException(
          'purchase_timeout',
          detail: 'no confirmation within ${_waitTimeout.inSeconds}s',
        );
      }

      final wait = remaining < _pollInterval ? remaining : _pollInterval;
      await Future<void>.delayed(wait);

      if (_disposed || (stillWaiting != null && !stillWaiting())) {
        paymentApiLog.warn('payment.poll.abandoned', {'paymentId': paymentId});
        _queueBackgroundSettle(
          paymentId: paymentId,
          idempotencyKey: idempotencyKey,
          onUnlocked: onUnlocked,
        );
        return;
      }

      if (DateTime.now().isAfter(deadline)) {
        paymentApiLog.warn('payment.poll.timeout', {
          'paymentId': paymentId,
          'polls': poll,
        });
        _queueBackgroundSettle(
          paymentId: paymentId,
          idempotencyKey: idempotencyKey,
          onUnlocked: onUnlocked,
        );
        throw DirectPaymentsException(
          'purchase_timeout',
          detail: 'no confirmation within ${_waitTimeout.inSeconds}s',
        );
      }

      poll += 1;
      final status = await _getStatus(paymentId);
      if (status == null) {
        consecutiveFailures += 1;
        paymentApiLog.warn('payment.poll.tickFailed', {
          'paymentId': paymentId,
          'n': poll,
          'inARow': consecutiveFailures,
        });
        if (consecutiveFailures >= momoPollFailureLimit) {
          _queueBackgroundSettle(
            paymentId: paymentId,
            idempotencyKey: idempotencyKey,
            onUnlocked: onUnlocked,
          );
          throw DirectPaymentsException('payment_unreachable');
        }
        continue;
      }

      consecutiveFailures = 0;
      paymentApiLog.step('payment.poll.tick', {
        'n': poll,
        'paymentId': paymentId,
        'status': status,
      });

      if (status == 'succeeded') {
        paymentApiLog.step('payment.charge.succeeded', {
          'paymentId': paymentId,
          'polls': poll,
        });
        await _clearPendingAndKey(idempotencyKey);
        await onUnlocked();
        return;
      }
      if (_isFailedTerminal(status)) {
        paymentApiLog.warn('payment.charge.terminal', {
          'paymentId': paymentId,
          'status': status,
        });
        await _clearPendingAndKey(idempotencyKey);
        throw DirectPaymentsException(
          directPaymentOutcomeCode(status),
          detail: 'terminal status: $status',
        );
      }
    }
  }

  /// Re-attaches to a persisted pending charge after app resume / restart / kill.
  Future<void> resumePendingPayment({
    required Future<void> Function() onUnlocked,
  }) async {
    if (_disposed) return;
    if (_activeChargeFlight != null || _backgroundSettle != null) return;
    final pending = await _pendingStore.read();
    if (pending == null) return;
    if (!_matchesCurrentUser(pending, _currentUid)) {
      return;
    }
    if (_isPendingExpired(pending)) {
      paymentApiLog.warn('payment.pending.expired', {
        'paymentId': pending.paymentId,
      });
      await _pendingStore.write(null);
      if (_openPaymentKey == pending.idempotencyKey) _openPaymentKey = null;
      return;
    }
    _openPaymentKey ??= pending.idempotencyKey;
    paymentApiLog.step('payment.pending.resume', {
      'paymentId': pending.paymentId,
    });
    _queueBackgroundSettle(
      paymentId: pending.paymentId,
      idempotencyKey: pending.idempotencyKey,
      onUnlocked: onUnlocked,
    );
  }

  /// Stops any in-flight background settle and clears the open key on sign-out
  /// or Google account switch so another account never inherits a prior attempt.
  void resetSession() {
    _settleEpoch++;
    _backgroundSettle = null;
    _backgroundPaymentId = null;
    _openPaymentKey = null;
  }

  bool _matchesCurrentUser(PendingDirectPayment pending, String? currentUid) {
    // Legacy records without a stored uid are allowed; when both exist they must match.
    if (pending.uid == null || currentUid == null) return true;
    return pending.uid == currentUid;
  }

  Future<bool> restore({Future<void> Function()? onUnlocked}) async {
    if (onUnlocked != null) {
      unawaited(
        resumePendingPayment(onUnlocked: onUnlocked).catchError((Object e, StackTrace st) {
          paymentApiLog.recordFailure('payment.pending.resumeError', e, st);
        }),
      );
    }
    final token = await _tryGetToken();
    if (token == null) {
      paymentApiLog.step('payment.restore.skippedNoAuth');
      return false;
    }
    final uri = Uri.parse('$baseUrl/entitlements/me').replace(
      queryParameters: {'orderId': IapConfig.premiumProductId},
    );
    final res = await _getWithAuthRetry(
      uri,
      token: token,
      includeDeviceId: true,
    );
    if (res.statusCode == 403) {
      throw DirectPaymentsException('device_limit');
    }
    if (res.statusCode != 200) {
      paymentApiLog.warn('payment.restore.httpError', {
        'status': res.statusCode,
      });
      return false;
    }
    final body = _decodeJsonMap(res.body);
    final products = body?['products'];
    // Require an explicit AOG product grant — never inherit FGM `premium: true`.
    final premium =
        products is Map && products[IapConfig.premiumProductId] == true;
    paymentApiLog.step('payment.restore.result', {
      'premium': premium,
      'product': IapConfig.premiumProductId,
    });
    if (premium) {
      await _pendingStore.write(null);
      _openPaymentKey = null;
    }
    return premium;
  }

  void dispose() {
    _disposed = true;
    _settleEpoch++;
    if (_ownsHttp) _http.close();
  }

  void _queueBackgroundSettle({
    required String paymentId,
    required String idempotencyKey,
    required Future<void> Function() onUnlocked,
  }) {
    if (_disposed || !isSafePaymentId(paymentId)) return;
    if (_backgroundSettle != null && _backgroundPaymentId == paymentId) return;

    final epoch = ++_settleEpoch;
    paymentApiLog.step('payment.background.start', {'paymentId': paymentId});
    final flight = _settleInBackground(
      paymentId: paymentId,
      idempotencyKey: idempotencyKey,
      onUnlocked: onUnlocked,
      epoch: epoch,
    );
    _backgroundPaymentId = paymentId;
    _backgroundSettle = flight;
    flight.whenComplete(() {
      if (identical(_backgroundSettle, flight)) {
        _backgroundSettle = null;
        _backgroundPaymentId = null;
      }
    }).ignore();
  }

  Future<void> _settleInBackground({
    required String paymentId,
    required String idempotencyKey,
    required Future<void> Function() onUnlocked,
    required int epoch,
  }) async {
    final deadline = DateTime.now().add(_backgroundTimeout);
    var pollEvery = _pollInterval;
    var polls = 0;
    var failures = 0;
    var delayFirst = false;

    while (!_disposed && epoch == _settleEpoch) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        paymentApiLog.warn('payment.background.timeout', {
          'paymentId': paymentId,
          'polls': polls,
        });
        return;
      }
      if (delayFirst) {
        final wait = remaining < pollEvery ? remaining : pollEvery;
        if (wait > Duration.zero) await Future<void>.delayed(wait);
        if (_disposed || epoch != _settleEpoch) return;
      }
      delayFirst = true;
      polls += 1;

      final status = await _getStatus(paymentId);
      if (_disposed || epoch != _settleEpoch) return;

      if (status == null) {
        failures += 1;
        paymentApiLog.warn('payment.background.tickFailed', {
          'paymentId': paymentId,
          'n': polls,
          'inARow': failures,
        });
        pollEvery = _backoff(pollEvery);
        if (failures >= 40) return;
        continue;
      }

      failures = 0;
      paymentApiLog.step('payment.background.tick', {
        'paymentId': paymentId,
        'n': polls,
        'status': status,
      });

      if (status == 'succeeded') {
        paymentApiLog.step('payment.background.unlocked', {
          'paymentId': paymentId,
          'polls': polls,
        });
        await _clearPendingAndKey(idempotencyKey);
        await onUnlocked();
        return;
      }
      if (status == 'forbidden') {
        // Payment belongs to another Google account; stop polling without erasing it.
        paymentApiLog.warn('payment.background.forbiddenStop', {
          'paymentId': paymentId,
        });
        return;
      }
      if (_isFailedTerminal(status)) {
        paymentApiLog.warn('payment.background.terminal', {
          'paymentId': paymentId,
          'status': status,
        });
        await _clearPendingAndKey(idempotencyKey);
        return;
      }

      pollEvery = _backoff(pollEvery);
    }
  }

  Duration _backoff(Duration current) {
    final minMs = _pollInterval.inMilliseconds;
    const maxMs = 60000;
    final next = (current.inMilliseconds * 2).clamp(
      minMs,
      maxMs < minMs ? minMs : maxMs,
    );
    return Duration(milliseconds: next);
  }

  bool _isPendingExpired(PendingDirectPayment pending) {
    final ageMs = DateTime.now().millisecondsSinceEpoch - pending.startedAtMs;
    return ageMs > momoPendingMaxAge.inMilliseconds;
  }

  bool _isFailedTerminal(String status) {
    return status == 'failed' ||
        status == 'cancelled' ||
        status == 'canceled' ||
        status == 'expired';
  }

  Future<void> _clearPendingAndKey(String idempotencyKey) async {
    await _pendingStore.write(null);
    if (_openPaymentKey == idempotencyKey) _openPaymentKey = null;
  }

  Future<String?> _tryGetToken({bool forceRefresh = false}) async {
    if (_tokenOverride != null) {
      return _tokenOverride(forceRefresh: forceRefresh);
    }
    final user = currentUser;
    if (user == null) return null;
    CrashlyticsService.setUserId(user.uid);
    try {
      return await user.getIdToken(forceRefresh);
    } catch (e, st) {
      paymentApiLog.recordFailure('payment.auth.tokenError', e, st);
      return null;
    }
  }

  Future<String> _requireToken({bool forceRefresh = false}) async {
    final token = await _tryGetToken(forceRefresh: forceRefresh);
    if (token == null || token.isEmpty) {
      paymentApiLog.warn('payment.auth.missingToken');
      throw DirectPaymentsException('auth_required');
    }
    return token;
  }

  Future<String?> _getStatus(String paymentId) async {
    if (!isSafePaymentId(paymentId)) return null;
    final token = await _tryGetToken();
    if (token == null) return null;
    final uri = Uri.parse(
      '$baseUrl/payments/${Uri.encodeComponent(paymentId)}',
    );
    try {
      final res = await _getWithAuthRetry(uri, token: token);
      if (res.statusCode == 403) {
        return 'forbidden';
      }
      if (res.statusCode == 404) {
        // Payment doc missing on server — stop polling forever.
        return 'failed';
      }
      if (res.statusCode != 200) {
        paymentApiLog.warn('payment.status.httpError', {
          'paymentId': paymentId,
          'status': res.statusCode,
        });
        return null;
      }
      final body = _decodeJsonMap(res.body);
      return body?['status'] as String?;
    } catch (e) {
      paymentApiLog.warn('payment.status.networkError', {
        'paymentId': paymentId,
        'error': e.runtimeType.toString(),
      });
      return null;
    }
  }

  Future<http.Response> _getWithAuthRetry(
    Uri uri, {
    required String token,
    bool includeDeviceId = false,
  }) async {
    final devId = includeDeviceId ? await deviceId() : null;
    var res = await _get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'X-Device-Id': ?devId,
      },
    );
    if (res.statusCode == 401) {
      final refreshed = await _tryGetToken(forceRefresh: true);
      if (refreshed != null && refreshed.isNotEmpty) {
        res = await _get(
          uri,
          headers: {
            'Authorization': 'Bearer $refreshed',
            'X-Device-Id': ?devId,
          },
        );
      }
    }
    return res;
  }

  Future<http.Response> _postWithAuthRetry(
    Uri uri, {
    required String token,
    required Object body,
  }) async {
    final devId = await deviceId();
    var res = await _post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'X-Device-Id': devId,
      },
      body: body,
    );
    if (res.statusCode == 401) {
      final refreshed = await _tryGetToken(forceRefresh: true);
      if (refreshed != null && refreshed.isNotEmpty) {
        res = await _post(
          uri,
          headers: {
            'Authorization': 'Bearer $refreshed',
            'Content-Type': 'application/json',
            'X-Device-Id': devId,
          },
          body: body,
        );
      }
    }
    return res;
  }

  Future<http.Response> _get(Uri uri, {Map<String, String>? headers}) async {
    final clock = Stopwatch()..start();
    paymentApiLog.request('GET', uri, headers: headers);
    try {
      final res = await _http
          .get(uri, headers: headers)
          .timeout(_requestTimeout);
      paymentApiLog.response(
        uri,
        res.statusCode,
        res.body,
        elapsedMs: clock.elapsedMilliseconds,
      );
      return res;
    } catch (e, st) {
      paymentApiLog.error('GET ${uri.path} network error', e, st);
      rethrow;
    }
  }

  Future<http.Response> _post(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) async {
    final clock = Stopwatch()..start();
    final encoded = body is String ? body : jsonEncode(body);
    paymentApiLog.request('POST', uri, headers: headers, body: encoded);
    try {
      final res = await _http
          .post(uri, headers: headers, body: encoded)
          .timeout(_requestTimeout);
      paymentApiLog.response(
        uri,
        res.statusCode,
        res.body,
        elapsedMs: clock.elapsedMilliseconds,
      );
      return res;
    } catch (e, st) {
      paymentApiLog.error('POST ${uri.path} network error', e, st);
      rethrow;
    }
  }

  String _randomId() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Map<String, dynamic>? _decodeJsonMap(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  String? _parseApiError(String body) {
    final json = _decodeJsonMap(body);
    final error = json?['error'];
    if (error is String && error.isNotEmpty) return error;
    return null;
  }
}
