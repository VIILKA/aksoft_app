import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class KyrgyzPhoneFormatter extends TextInputFormatter {
  static const _prefix = '+996 ';
  static final _digits = RegExp(r'\d');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitsOnly = newValue.text.characters
        .where((c) => _digits.hasMatch(c))
        .join();

    if (digitsOnly.startsWith('996')) {
      digitsOnly = digitsOnly.substring(3);
    }

    if (digitsOnly.length > 9) digitsOnly = digitsOnly.substring(0, 9);

    final b = StringBuffer(_prefix);
    final p1 = digitsOnly.substring(0, min(3, digitsOnly.length));
    final p2 = digitsOnly.length > 3
        ? digitsOnly.substring(3, min(6, digitsOnly.length))
        : '';
    final p3 = digitsOnly.length > 6 ? digitsOnly.substring(6) : '';

    b.write(p1);
    if (p2.isNotEmpty) b.write(' $p2');
    if (p3.isNotEmpty) b.write(' $p3');

    final formatted = b.toString();

    final sel = max(_prefix.length, formatted.length);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: sel),
    );
  }

  static bool isValid(String value) =>
      RegExp(r'^\+996 \d{3} \d{3} \d{3}$').hasMatch(value);
}
