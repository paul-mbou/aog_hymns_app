/// Cameroon Mobile Money MSISDN rules by operator (Orange / MTN).
///
/// Prefix sources (ART-style allocations used by MoMo UIs, 2025–2026):
/// - Orange: 64x, 655–659, 686–689, 69x
/// - MTN: 650–654, 67x, 680–683
/// - Nexttel (66x, 684–685) is neither Orange Money nor MTN MoMo.
library;

enum CmMomoPhoneIssue { none, invalidFormat, wrongOperator }

class CmMomoPhoneValidation {
  const CmMomoPhoneValidation._(this.issue, {this.expectedOperator});

  const CmMomoPhoneValidation.ok() : this._(CmMomoPhoneIssue.none);

  const CmMomoPhoneValidation.invalidFormat()
    : this._(CmMomoPhoneIssue.invalidFormat);

  const CmMomoPhoneValidation.wrongOperator(String operator)
    : this._(CmMomoPhoneIssue.wrongOperator, expectedOperator: operator);

  final CmMomoPhoneIssue issue;
  final String? expectedOperator;

  bool get isOk => issue == CmMomoPhoneIssue.none;
}

abstract final class CmMomoPhone {
  /// Orange Money local MSISDN (9 digits starting with 6).
  static final RegExp _orangePattern = RegExp(
    r'^6(4\d|5[5-9]|8[6-9]|9\d)\d{6}$',
  );

  /// MTN MoMo local MSISDN (9 digits starting with 6).
  static final RegExp _mtnPattern = RegExp(r'^6(5[0-4]|7\d|8[0-3])\d{6}$');

  /// Normalizes to 9-digit local CM mobile, or null if invalid.
  static String? normalizeLocal(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    var local = digits;
    if (local.startsWith('237') && local.length >= 12) {
      local = local.substring(3);
    }
    if (local.length > 9) {
      local = local.substring(local.length - 9);
    }
    if (local.length == 9 && local.startsWith('6')) {
      return local;
    }
    return null;
  }

  /// Display format: `6 XX XX XX XX` (space after 6, then pairs).
  static String formatDisplay(String raw) {
    final digits = stripDigits(raw);
    if (digits.isEmpty) return '';

    final local = _localDigitsForDisplay(digits);
    if (local.isEmpty) return '';

    final buffer = StringBuffer(local[0]);
    for (var i = 1; i < local.length; i += 2) {
      buffer.write(' ');
      final end = i + 2 <= local.length ? i + 2 : local.length;
      buffer.write(local.substring(i, end));
    }
    return buffer.toString();
  }

  static String stripDigits(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  static String _localDigitsForDisplay(String digits) {
    var local = digits;
    if (local.startsWith('237') && local.length > 3) {
      local = local.substring(3);
    }
    if (local.length > 9) {
      local = local.substring(local.length - 9);
    }
    return local;
  }

  static int cursorAfterDigitCount(String formatted, int digitCount) {
    if (digitCount <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < formatted.length; i++) {
      if (formatted.codeUnitAt(i) >= 0x30 && formatted.codeUnitAt(i) <= 0x39) {
        seen++;
        if (seen >= digitCount) return i + 1;
      }
    }
    return formatted.length;
  }

  static CmMomoPhoneValidation validate(
    String raw,
    String gatewayShortcode, {
    String? operatorLabel,
  }) {
    final local = normalizeLocal(raw);
    if (local == null) {
      return const CmMomoPhoneValidation.invalidFormat();
    }
    final kind = _operatorKind(gatewayShortcode);
    if (kind == null) {
      return const CmMomoPhoneValidation.ok();
    }
    final matches = kind == _OperatorKind.orange
        ? _orangePattern.hasMatch(local)
        : _mtnPattern.hasMatch(local);
    if (!matches) {
      final label = operatorLabel?.trim();
      return CmMomoPhoneValidation.wrongOperator(
        label != null && label.isNotEmpty
            ? label
            : (kind == _OperatorKind.orange ? 'Orange' : 'MTN'),
      );
    }
    return const CmMomoPhoneValidation.ok();
  }

  static String? hintForGateway(String gatewayShortcode) {
    return switch (_operatorKind(gatewayShortcode)) {
      _OperatorKind.orange => '6 XX XX XX XX',
      _OperatorKind.mtn => '6 XX XX XX XX',
      null => '6 XX XX XX XX',
    };
  }

  static _OperatorKind? _operatorKind(String gatewayShortcode) {
    final upper = gatewayShortcode.toUpperCase();
    if (upper.contains('ORANGE')) return _OperatorKind.orange;
    if (upper.contains('MTN')) return _OperatorKind.mtn;
    return null;
  }
}

enum _OperatorKind { orange, mtn }
