import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Closes the on-screen keyboard.
///
/// iOS number and phone pads have no Done/Return key, so screens that take a
/// fixed-length number (mobile, OTP) close the keyboard themselves once it is
/// complete. Unfocusing closes the text input connection; the explicit hide
/// also covers the case where the field keeps focus.
void hideKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
  SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
}

/// Keeps a mobile number to its 10 digits.
///
/// Strips spaces, dashes and the "+" of the phone pad. A pasted or autofilled
/// number with a +91 / 91 country code or a leading 0 is reduced to its last
/// 10 digits; any other extra digit is refused.
class MobileNumberFormatter extends TextInputFormatter {
  static const int length = 10;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > length) {
      final prefixed = (digits.length == 12 && digits.startsWith('91')) ||
          (digits.length == 11 && digits.startsWith('0'));
      if (prefixed) {
        digits = digits.substring(digits.length - length);
      } else if (oldValue.text.length <= length) {
        return oldValue;
      } else {
        digits = digits.substring(0, length);
      }
    }
    if (digits == newValue.text) return newValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
