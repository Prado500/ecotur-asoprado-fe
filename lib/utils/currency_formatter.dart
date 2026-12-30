import 'package:flutter/services.dart';

/// An amount in Colombian pesos as a person reads it: "$85.000".
///
/// The client shows whole pesos: an amount with cents is rounded to the
/// nearest peso.
String formatCop(num amount) {
  final pesos = amount.round();
  final grouped = _groupThousands(pesos.abs().toString());
  return pesos < 0 ? '-\$$grouped' : '\$$grouped';
}

/// Formatter that injects Colombian Peso thousands separators (.) in real-time.
/// It intercepts user keystrokes to format inputs like '50000' into '50.000'.
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    // Extract digits exclusively to prevent non-numeric characters from breaking the parse
    String digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final formatted = _groupThousands(digitsOnly);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Inserts dots every 3 digits from right to left using a string buffer.
///
/// One function groups the price a person types and the price a person
/// reads, so the two never differ.
String _groupThousands(String digits) {
  final buffer = StringBuffer();
  int count = 0;
  for (int i = digits.length - 1; i >= 0; i--) {
    buffer.write(digits[i]);
    count++;
    if (count % 3 == 0 && i != 0) {
      buffer.write('.');
    }
  }
  return buffer.toString().split('').reversed.join('');
}
