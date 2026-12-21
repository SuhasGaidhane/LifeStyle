// The login field keeps the WhatsApp number to 10 digits, so the keyboard can
// close itself once the number is complete (iOS phone pad has no Done key).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle/app/utils/keyboard.dart';

void main() {
  final f = MobileNumberFormatter();

  String apply(String oldText, String newText) => f
      .formatEditUpdate(
        TextEditingValue(
            text: oldText,
            selection: TextSelection.collapsed(offset: oldText.length)),
        TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newText.length)),
      )
      .text;

  test('typing keeps digits only', () {
    expect(apply('', '9'), '9');
    expect(apply('98765', '98765 '), '98765');
    expect(apply('', '+'), '');
  });

  test('an 11th typed digit is refused', () {
    expect(apply('9876543210', '98765432101'), '9876543210');
  });

  test('pasted numbers with a country code or leading 0 keep the last 10 digits', () {
    expect(apply('', '+91 98765 43210'), '9876543210');
    expect(apply('', '919876543210'), '9876543210');
    expect(apply('', '09876543210'), '9876543210');
    expect(apply('', '98765-43210'), '9876543210');
  });

  test('the App Review demo number passes unchanged', () {
    expect(apply('', '5555500001'), '5555500001');
  });
}
