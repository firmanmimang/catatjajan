import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats `1234` -> `1,234` (uses current locale separators)
class ThousandsFormatter extends TextInputFormatter {
  ThousandsFormatter({this.allowNegative = false, String? locale})
    : _format = NumberFormat.decimalPattern(locale);

  final bool allowNegative;
  final NumberFormat _format;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;

    // Keep minus (optional) only at start
    var isNeg = false;
    if (allowNegative && text.startsWith('-')) {
      isNeg = true;
      text = text.substring(1);
    }

    // Strip everything except digits
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      final t = isNeg ? '-' : '';
      return TextEditingValue(
        text: t,
        selection: TextSelection.collapsed(offset: t.length),
      );
    }

    final number = int.parse(digits);
    final formatted = (isNeg ? '-' : '') + _format.format(number);

    // Put caret at the end (simple & stable)
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
