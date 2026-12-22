import 'dart:convert';

import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';

enum PlayVerification { valid, invalid, pending, unverified }

/// Asks the backend to check a Google Play purchase token.
///
/// Only explicit `invalid` or `pending` verdicts block unlock: network failures
/// and an unconfigured Play Developer API never lock out a paying user.
class PlayPurchaseVerifier {
  PlayPurchaseVerifier({http.Client? httpClient})
    : _http = httpClient ?? http.Client(),
      _ownsHttp = httpClient == null;

  static const _baseUrl = String.fromEnvironment(
    'PAYMENTS_BASE_URL',
    defaultValue:
        'https://us-central1-studio-2294305185-c0b44.cloudfunctions.net/api',
  );
  static const _timeout = Duration(seconds: 15);

  final http.Client _http;
  final bool _ownsHttp;

  Future<PlayVerification> verify(PurchaseDetails purchase) async {
    final data = purchase.verificationData;
    if (data.source != 'google_play' || data.serverVerificationData.isEmpty) {
      return PlayVerification.unverified;
    }
    try {
      final res = await _http
          .post(
            Uri.parse('$_baseUrl/play/verify'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'productId': purchase.productID,
              'purchaseToken': data.serverVerificationData,
            }),
          )
          .timeout(_timeout);
      if (res.statusCode != 200) return PlayVerification.unverified;
      final body = jsonDecode(res.body);
      final status = body is Map ? body['status'] : null;
      return switch (status) {
        'valid' => PlayVerification.valid,
        'invalid' => PlayVerification.invalid,
        'pending' => PlayVerification.pending,
        _ => PlayVerification.unverified,
      };
    } catch (e, st) {
      CrashlyticsService.recordNonFatal('play.verify.networkError', e, st);
      if (kDebugMode) debugPrint('play verify failed: $e');
      return PlayVerification.unverified;
    }
  }

  void dispose() {
    if (_ownsHttp) _http.close();
  }
}
