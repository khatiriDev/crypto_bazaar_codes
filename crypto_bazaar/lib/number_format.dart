import 'package:flutter/services.dart';

// جدا کردن سه رقم سه رقم
String formatNumber(double number, {int digits = 2}) {
  List<String> parts = number.toStringAsFixed(digits).split('.');
  parts[0] = groupDigits(parts[0]);
  return parts.join('.');
}

// برای مقدار ارز: صفرهای اضافه اعشار حذف می‌شوند
String formatAmount(double number) {
  return formatNumber(number, digits: 8).replaceFirst(RegExp(r'\.?0+$'), '');
}

String groupDigits(String text) {
  return text.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',');
}

String cleanNumber(String text) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  for (int i = 0; i < 10; i++) {
    text = text.replaceAll(persian[i], '$i');
  }
  return text.replaceAll('٫', '.').replaceAll(RegExp(r'[,٬\s]'), '');
}

double? parseNumber(String text) => double.tryParse(cleanNumber(text));

// سه رقم سه رقم جدا کردن هنگام تایپ
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = cleanNumber(newValue.text);
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) return oldValue;

    List<String> parts = text.split('.');
    parts[0] = groupDigits(parts[0]);
    String result = parts.join('.');
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}