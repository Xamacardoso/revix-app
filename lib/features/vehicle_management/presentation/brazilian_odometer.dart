import 'package:flutter/services.dart';

String formatBrazilianOdometer(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  return digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
}

int? parseBrazilianOdometer(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

class BrazilianOdometerInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatBrazilianOdometer(newValue.text);
    final baseDigitOffset = _digitCountBefore(
      newValue.text,
      newValue.selection.baseOffset,
    );
    final extentDigitOffset = _digitCountBefore(
      newValue.text,
      newValue.selection.extentOffset,
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: _offsetAfterDigits(formatted, baseDigitOffset),
        extentOffset: _offsetAfterDigits(formatted, extentDigitOffset),
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
      composing: TextRange.empty,
    );
  }

  int _digitCountBefore(String text, int offset) {
    final end = offset.clamp(0, text.length);
    return RegExp(r'\d').allMatches(text.substring(0, end)).length;
  }

  int _offsetAfterDigits(String text, int digitCount) {
    if (digitCount <= 0) return 0;
    var digitsSeen = 0;
    for (var index = 0; index < text.length; index++) {
      if (RegExp(r'\d').hasMatch(text[index])) {
        digitsSeen++;
        if (digitsSeen == digitCount) return index + 1;
      }
    }
    return text.length;
  }
}
