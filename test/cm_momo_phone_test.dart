import 'package:aog_hymns_app/app/payment/direct/cm_momo_phone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CmMomoPhone.normalizeLocal', () {
    test('accepts 9-digit local', () {
      expect(CmMomoPhone.normalizeLocal('677123456'), '677123456');
    });

    test('strips +237 prefix', () {
      expect(CmMomoPhone.normalizeLocal('+237677123456'), '677123456');
    });

    test('rejects invalid numbers', () {
      expect(CmMomoPhone.normalizeLocal('abc'), isNull);
      expect(CmMomoPhone.normalizeLocal('512345678'), isNull);
    });
  });

  group('CmMomoPhone.validate', () {
    test('MTN number with MTN gateway', () {
      final r = CmMomoPhone.validate('677123456', 'CM_MTNMOMO');
      expect(r.isOk, isTrue);
    });

    test('Orange number with Orange gateway', () {
      final r = CmMomoPhone.validate('699123456', 'CM_ORANGE');
      expect(r.isOk, isTrue);
    });

    test('686–689 are Orange Money (incl. reported 686708482)', () {
      for (final n in ['686708482', '687123456', '688123456', '689123456']) {
        expect(CmMomoPhone.validate(n, 'CM_ORANGE').isOk, isTrue, reason: n);
        expect(
          CmMomoPhone.validate(n, 'CM_MTNMOMO').issue,
          CmMomoPhoneIssue.wrongOperator,
          reason: n,
        );
      }
    });

    test('64x and 655–659 are Orange', () {
      for (final n in ['640123456', '649123456', '655123456', '659123456']) {
        expect(CmMomoPhone.validate(n, 'CM_ORANGE').isOk, isTrue, reason: n);
      }
    });

    test('680–683 remain MTN; 684–685 are neither', () {
      expect(CmMomoPhone.validate('680123456', 'CM_MTNMOMO').isOk, isTrue);
      expect(CmMomoPhone.validate('683123456', 'CM_MTNMOMO').isOk, isTrue);
      expect(
        CmMomoPhone.validate('684123456', 'CM_MTNMOMO').issue,
        CmMomoPhoneIssue.wrongOperator,
      );
      expect(
        CmMomoPhone.validate('684123456', 'CM_ORANGE').issue,
        CmMomoPhoneIssue.wrongOperator,
      );
    });

    test('Orange number with MTN gateway fails', () {
      final r = CmMomoPhone.validate('699123456', 'CM_MTNMOMO');
      expect(r.issue, CmMomoPhoneIssue.wrongOperator);
    });

    test('MTN number with Orange gateway fails', () {
      final r = CmMomoPhone.validate('677123456', 'CM_ORANGE');
      expect(r.issue, CmMomoPhoneIssue.wrongOperator);
    });

    test('uses operator label when provided', () {
      final r = CmMomoPhone.validate(
        '677123456',
        'CM_ORANGE',
        operatorLabel: 'Orange Money',
      );
      expect(r.expectedOperator, 'Orange Money');
    });
  });

  group('CmMomoPhone.formatDisplay', () {
    test('formats full number as 6 XX XX XX XX', () {
      expect(CmMomoPhone.formatDisplay('677123456'), '6 77 12 34 56');
    });

    test('formats partial input', () {
      expect(CmMomoPhone.formatDisplay('6'), '6');
      expect(CmMomoPhone.formatDisplay('67'), '6 7');
      expect(CmMomoPhone.formatDisplay('677'), '6 77');
      expect(CmMomoPhone.formatDisplay('67712'), '6 77 12');
    });

    test('strips country code while formatting', () {
      expect(CmMomoPhone.formatDisplay('237677123456'), '6 77 12 34 56');
    });
  });

  group('CmMomoPhone.hintForGateway', () {
    test('returns display hint', () {
      expect(CmMomoPhone.hintForGateway('CM_ORANGE'), '6 XX XX XX XX');
      expect(CmMomoPhone.hintForGateway('CM_MTNMOMO'), '6 XX XX XX XX');
    });
  });
}
