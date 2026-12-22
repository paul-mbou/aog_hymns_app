import 'dart:convert';

import 'package:aog_hymns_app/core/services/crashlytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Payment telemetry logger:
/// - Debug console: rich pretty logs (`kDebugMode` only).
/// - Production Crashlytics: scrubbed, PII-free breadcrumbs + non-fatal reports.
/// Never sends raw bodies, tokens, emails, or unmasked phone numbers to Crashlytics.
final paymentApiLog = PaymentApiLog._();

class PaymentApiLog {
  PaymentApiLog._();

  Logger? _logger;

  Logger get _log => _logger ??= Logger(
    filter: _DebugOnlyFilter(),
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 6,
      lineLength: 100,
      colors: true,
      printEmojis: false,
    ),
  );

  void step(String stage, [Map<String, Object?> details = const {}]) {
    CrashlyticsService.logBreadcrumb(stage, details);
    if (!kDebugMode) return;
    _log.i(CrashlyticsService.formatPaymentEvent(stage, details));
  }

  void warn(String stage, [Map<String, Object?> details = const {}]) {
    CrashlyticsService.logBreadcrumb('WARN:$stage', details);
    if (!kDebugMode) return;
    _log.w(CrashlyticsService.formatPaymentEvent(stage, details));
  }

  void recordFailure(
    String stage,
    Object error, [
    StackTrace? stackTrace,
    Map<String, Object?> details = const {},
  ]) {
    CrashlyticsService.recordNonFatal(stage, error, stackTrace, details);
    if (!kDebugMode) return;
    _log.e(
      CrashlyticsService.formatPaymentEvent(stage, {
        ...details,
        'errorType': error.runtimeType,
      }),
      error: error,
      stackTrace: stackTrace,
    );
  }

  void request(
    String method,
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) {
    CrashlyticsService.logBreadcrumb('http.request', {
      'method': method,
      'path': uri.path,
      'auth': headers?.containsKey('Authorization') == true ? 'present' : 'none',
    });
    if (!kDebugMode) return;
    _log.i(
      '→ $method $uri\n'
      '  headers: ${_redactHeaders(headers)}\n'
      '${body != null ? '  body: ${_formatBody(body)}' : ''}',
    );
  }

  void response(Uri uri, int statusCode, String body, {int? elapsedMs}) {
    CrashlyticsService.logBreadcrumb('http.response', {
      'path': uri.path,
      'status': statusCode,
      'ms': ?elapsedMs,
    });
    if (!kDebugMode) return;
    final preview = _truncate(body);
    if (statusCode >= 400) {
      _log.e('← $statusCode $uri\n  body: $preview');
    } else {
      _log.d('← $statusCode $uri\n  body: $preview');
    }
  }

  void info(String message) {
    CrashlyticsService.logBreadcrumb(message);
    if (!kDebugMode) return;
    _log.i(message);
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (error != null) {
      CrashlyticsService.recordNonFatal(message, error, stackTrace);
    } else {
      CrashlyticsService.logBreadcrumb('ERROR:$message');
    }
    if (!kDebugMode) return;
    _log.e(message, error: error, stackTrace: stackTrace);
  }

  Map<String, String>? _redactHeaders(Map<String, String>? headers) {
    if (headers == null) return null;
    return headers.map((key, value) {
      if (key.toLowerCase() == 'authorization') {
        return MapEntry(key, 'Bearer ***');
      }
      return MapEntry(key, value);
    });
  }

  String _formatBody(Object body) {
    if (body is String) {
      return _truncate(_maskSensitiveJson(body));
    }
    try {
      return _truncate(_maskSensitiveJson(jsonEncode(body)));
    } catch (_) {
      return body.toString();
    }
  }

  String _maskSensitiveJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final copy = Map<String, dynamic>.of(decoded);
        if (copy.containsKey('phoneNumber')) {
          copy['phoneNumber'] = maskPhoneForLog('${copy['phoneNumber']}');
        }
        if (copy.containsKey('phone')) {
          copy['phone'] = maskPhoneForLog('${copy['phone']}');
        }
        return jsonEncode(copy);
      }
    } catch (_) {
      // non-JSON body
    }
    return raw;
  }

  String _truncate(String text, {int max = 1200}) {
    if (text.length <= max) return text;
    return '${text.substring(0, max)}… (${text.length} chars)';
  }
}

class _DebugOnlyFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) => kDebugMode;
}
