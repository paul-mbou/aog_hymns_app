import 'package:aog_hymns_app/app/payment/direct/cm_momo_phone.dart';
import 'package:flutter/services.dart';

/// Formats Cameroon MoMo numbers as `6 XX XX XX XX` while typing.
class CmMomoPhoneInputFormatter extends TextInputFormatter {
  const CmMomoPhoneInputFormatter();
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final selectionIndex = newValue.selection.end.clamp(
      0,
      newValue.text.length,
    );
    final digitsBeforeCursor = CmMomoPhone.stripDigits(
      newValue.text.substring(0, selectionIndex),
    ).length;

    final formatted = CmMomoPhone.formatDisplay(newValue.text);
    final cursor = CmMomoPhone.cursorAfterDigitCount(
      formatted,
      digitsBeforeCursor,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
