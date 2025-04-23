import 'package:flutter/services.dart';

class PriceInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    if (newText.isEmpty) {
      return newValue;
    }

    final RegExp doublePattern = RegExp(r'^\d*\.?\d*$');

    return doublePattern.hasMatch(newText) ? newValue : oldValue;
  }
}
