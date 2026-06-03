import 'package:flutter/services.dart';

/// Validation rules for the expense amount field.
abstract final class ExpenseAmountValidation {
  static const double maxAmount = 999999.99;

  static String? validate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Amount is required';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a valid number (max 2 decimal places)';
    }
    final parsed = double.tryParse(text);
    if (parsed == null || parsed <= 0) {
      return 'Amount must be greater than 0';
    }
    if (parsed > maxAmount) {
      return 'Amount cannot exceed ${maxAmount.toStringAsFixed(2)}';
    }
    return null;
  }
}

/// Allows digits and a single decimal point (max 2 fractional digits).
class ExpenseAmountInputFormatter extends TextInputFormatter {
  const ExpenseAmountInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (!RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) return oldValue;
    if (text.contains('.')) {
      final parts = text.split('.');
      if (parts.length > 2) return oldValue;
    }
    final parsed = double.tryParse(text);
    if (parsed != null && parsed > ExpenseAmountValidation.maxAmount) {
      return oldValue;
    }
    return newValue;
  }
}
