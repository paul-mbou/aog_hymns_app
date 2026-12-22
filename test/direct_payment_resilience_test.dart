import 'dart:convert';

import 'package:aog_hymns_app/app/payment/direct/direct_apk_updater.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_payments_client.dart';
import 'package:aog_hymns_app/app/payment/direct/pending_payment_store.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('isSafePaymentId', () {
    test('accepts idem_, pay_, and UUID payment ids', () {
      expect(isSafePaymentId('idem_uid123_abc987654321'), isTrue);
      expect(isSafePaymentId('pay_a1b2c3d4e5f6'), isTrue);
      expect(isSafePaymentId('550e8400-e29b-41d4-a716-446655440000'), isTrue);
    });

    test('rejects empty, overly long, or unsafe path characters', () {
      expect(isSafePaymentId(''), isFalse);
      expect(isSafePaymentId('../evil'), isFalse);
      expect(isSafePaymentId('pay/123'), isFalse);
      expect(isSafePaymentId('pay 123'), isFalse);
      expect(isSafePaymentId('a' * 201), isFalse);
    });
  });

  group('PendingDirectPayment serialization', () {
    test('round-trips valid JSON and ignores corrupt data', () {
      const pending = PendingDirectPayment(
        paymentId: 'idem_u1_key12345678',
        idempotencyKey: 'key12345678',
        startedAtMs: 1730000000000,
        gateway: 'CM_MTNMOMO',
      );
      final parsed = PendingDirectPayment.fromJson(pending.toJson());
      expect(parsed, isNotNull);
      expect(parsed!.paymentId, pending.paymentId);
      expect(parsed.idempotencyKey, pending.idempotencyKey);
      expect(parsed.startedAtMs, pending.startedAtMs);
      expect(parsed.gateway, pending.gateway);

      expect(PendingDirectPayment.fromJson('not-json'), isNull);
      expect(PendingDirectPayment.fromJson('{}'), isNull);
      expect(
        PendingDirectPayment.fromJson(
          jsonEncode({
            'paymentId': '../bad',
            'idempotencyKey': 'k1',
            'startedAtMs': 1,
          }),
        ),
        isNull,
      );
    });
  });

  group('DirectPaymentsClient resilience', () {
    test('persists pending charge, settles in background after UI timeout, and unlocks', () async {
      final store = MemoryPendingPaymentStore();
      var statusCalls = 0;
      var unlocked = false;

      final mockHttp = MockClient((req) async {
        if (req.method == 'POST' && req.url.path.endsWith('/payments/charges')) {
          return http.Response(
            jsonEncode({
              'paymentId': 'idem_user1_abcdefgh',
              'status': 'awaiting_user',
            }),
            201,
          );
        }
        if (req.method == 'GET' &&
            req.url.path.endsWith('/payments/idem_user1_abcdefgh')) {
          statusCalls += 1;
          // Succeed on a later poll after the short UI timeout has fired.
          final status = statusCalls >= 3 ? 'succeeded' : 'awaiting_user';
          return http.Response(
            jsonEncode({
              'paymentId': 'idem_user1_abcdefgh',
              'status': status,
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final client = DirectPaymentsClient(
        httpClient: mockHttp,
        pendingStore: store,
        tokenProvider: ({bool forceRefresh = false}) async => 'tok',
        deviceIdProvider: () async => 'dev-1234',
        pollInterval: const Duration(milliseconds: 15),
        waitTimeout: const Duration(milliseconds: 25),
        backgroundTimeout: const Duration(seconds: 2),
      );
      addTearDown(client.dispose);

      await expectLater(
        client.chargeAndWait(
          momo: const MoMoPurchaseDetails(
            gateway: 'CM_MTNMOMO',
            phoneNumber: '677001122',
          ),
          onUnlocked: () async => unlocked = true,
        ),
        throwsA(
          isA<DirectPaymentsException>().having(
            (e) => e.code,
            'code',
            'purchase_timeout',
          ),
        ),
      );

      // Pending charge must still be stored right after UI timeout.
      expect(store.current?.paymentId, 'idem_user1_abcdefgh');

      // Wait briefly for the background settle loop to observe `succeeded`.
      for (var i = 0; i < 40 && !unlocked; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(unlocked, isTrue);
      expect(store.current, isNull);
    });

    test('reuses persisted idempotencyKey on retry after app kill', () async {
      final store = MemoryPendingPaymentStore()
        ..current = PendingDirectPayment(
          paymentId: 'idem_u1_persistedkey1',
          idempotencyKey: 'persistedkey1',
          startedAtMs: DateTime.now().millisecondsSinceEpoch,
          gateway: 'CM_ORANGE',
        );

      String? sentIdempotencyKey;
      var unlocked = false;

      final mockHttp = MockClient((req) async {
        if (req.method == 'POST' && req.url.path.endsWith('/payments/charges')) {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          sentIdempotencyKey = body['idempotencyKey'] as String?;
          return http.Response(
            jsonEncode({
              'paymentId': 'idem_u1_persistedkey1',
              'status': 'succeeded',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final client = DirectPaymentsClient(
        httpClient: mockHttp,
        pendingStore: store,
        tokenProvider: ({bool forceRefresh = false}) async => 'tok',
        deviceIdProvider: () async => 'dev-1234',
      );
      addTearDown(client.dispose);

      await client.chargeAndWait(
        momo: const MoMoPurchaseDetails(
          gateway: 'CM_ORANGE',
          phoneNumber: '699001122',
        ),
        onUnlocked: () async => unlocked = true,
      );

      expect(sentIdempotencyKey, 'persistedkey1');
      expect(unlocked, isTrue);
      expect(store.current, isNull);
    });

    test('resumePendingPayment unlocks after restart without new charge', () async {
      final store = MemoryPendingPaymentStore()
        ..current = PendingDirectPayment(
          paymentId: 'idem_u2_restartkey',
          idempotencyKey: 'restartkey',
          startedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
      var unlocked = false;

      final mockHttp = MockClient((req) async {
        if (req.method == 'GET' &&
            req.url.path.endsWith('/payments/idem_u2_restartkey')) {
          return http.Response(
            jsonEncode({
              'paymentId': 'idem_u2_restartkey',
              'status': 'succeeded',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final client = DirectPaymentsClient(
        httpClient: mockHttp,
        pendingStore: store,
        tokenProvider: ({bool forceRefresh = false}) async => 'tok',
        deviceIdProvider: () async => 'dev-1234',
        pollInterval: const Duration(milliseconds: 10),
        backgroundTimeout: const Duration(seconds: 2),
      );
      addTearDown(client.dispose);

      await client.resumePendingPayment(onUnlocked: () async => unlocked = true);
      for (var i = 0; i < 40 && !unlocked; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      expect(unlocked, isTrue);
      expect(store.current, isNull);
    });

    test('refreshes Firebase token automatically on 401 during restore', () async {
      var refreshCalls = 0;
      final mockHttp = MockClient((req) async {
        if (req.headers['Authorization'] == 'Bearer stale-token') {
          return http.Response('{"error":"unauthorized"}', 401);
        }
        if (req.headers['Authorization'] == 'Bearer fresh-token') {
          return http.Response(jsonEncode({'premium': true}), 200);
        }
        return http.Response('{}', 500);
      });

      final client = DirectPaymentsClient(
        httpClient: mockHttp,
        pendingStore: MemoryPendingPaymentStore(),
        tokenProvider: ({bool forceRefresh = false}) async {
          if (forceRefresh) {
            refreshCalls += 1;
            return 'fresh-token';
          }
          return 'stale-token';
        },
        deviceIdProvider: () async => 'dev-1234',
      );
      addTearDown(client.dispose);

      final restored = await client.restore();
      expect(restored, isTrue);
      expect(refreshCalls, 1);
    });

    test('isolates pending charge per signed-in UID across account switches', () async {
      final store = MemoryPendingPaymentStore()
        ..current = PendingDirectPayment(
          paymentId: 'idem_u1_otheruser',
          idempotencyKey: 'otheruser',
          startedAtMs: DateTime.now().millisecondsSinceEpoch,
          uid: 'uid_user_1',
        );
      var activeUid = 'uid_user_2';
      var statusFetched = false;
      var unlocked = false;

      final mockHttp = MockClient((req) async {
        statusFetched = true;
        return http.Response(jsonEncode({'status': 'succeeded'}), 200);
      });

      final client = DirectPaymentsClient(
        httpClient: mockHttp,
        pendingStore: store,
        tokenProvider: ({bool forceRefresh = false}) async => 'tok',
        uidProvider: () => activeUid,
        deviceIdProvider: () async => 'dev-1234',
        pollInterval: const Duration(milliseconds: 10),
        backgroundTimeout: const Duration(seconds: 2),
      );
      addTearDown(client.dispose);

      // User 2 must not poll or unlock User 1's pending charge.
      await client.resumePendingPayment(onUnlocked: () async => unlocked = true);
      expect(statusFetched, isFalse);
      expect(unlocked, isFalse);
      expect(store.current?.uid, 'uid_user_1');

      // When User 1 signs back in, their pending charge still settles & unlocks.
      client.resetSession();
      activeUid = 'uid_user_1';
      await client.resumePendingPayment(onUnlocked: () async => unlocked = true);
      for (var i = 0; i < 40 && !unlocked; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      expect(statusFetched, isTrue);
      expect(unlocked, isTrue);
      expect(store.current, isNull);
    });
  });

  group('DirectUpdateManifest URL hardening', () {
    const validSha =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

    test('accepts strict GitHub release URL', () {
      final manifest = DirectUpdateManifest.tryParse({
        'versionCode': 42,
        'apkUrl':
            'https://github.com/paul-mbou/ag-hymns-apk/releases/download/direct-v1.5.0/app-direct.apk',
        'sha256': validSha,
      });
      expect(manifest, isNotNull);
      expect(manifest!.versionCode, 42);
    });

    test('rejects path traversal, userInfo, query, fragment, or custom port', () {
      final badUrls = [
        'https://github.com/paul-mbou/ag-hymns-apk/releases/download/../../evil/app.apk',
        'https://attacker@github.com/paul-mbou/ag-hymns-apk/releases/download/v1/app.apk',
        'https://github.com:8443/paul-mbou/ag-hymns-apk/releases/download/v1/app.apk',
        'https://github.com/paul-mbou/ag-hymns-apk/releases/download/v1/app.apk?x=1',
        'https://github.com/paul-mbou/ag-hymns-apk/releases/download/v1/app.apk#frag',
        'http://github.com/paul-mbou/ag-hymns-apk/releases/download/v1/app.apk',
      ];
      for (final url in badUrls) {
        expect(
          DirectUpdateManifest.tryParse({
            'versionCode': 42,
            'apkUrl': url,
            'sha256': validSha,
          }),
          isNull,
          reason: 'Should reject $url',
        );
      }
    });
  });
}
