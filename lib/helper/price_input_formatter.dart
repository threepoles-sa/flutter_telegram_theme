import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class PriceInputFormatter extends TextInputFormatter {
  final NumberFormat _numberFormat = NumberFormat.currency(locale: 'en_US', symbol: '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
      );
    }

    // Parse the input value to remove non-digits
    double inputValue = double.parse(newValue.text.replaceAll(RegExp(r'[^\d]'), ''));

    // Format the input value as currency
    String formattedValue = _numberFormat.format(inputValue / 100);

    return TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }
}
