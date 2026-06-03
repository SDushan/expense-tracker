import 'package:expense_tracker/features/expenses/domain/expense_amount_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseAmountValidation.validate', () {
    test('returns error when empty', () {
      expect(ExpenseAmountValidation.validate(''), isNotNull);
      expect(ExpenseAmountValidation.validate(null), isNotNull);
    });

    test('returns error for non-numeric input', () {
      expect(ExpenseAmountValidation.validate('abc'), isNotNull);
      expect(ExpenseAmountValidation.validate('12.3.4'), isNotNull);
    });

    test('returns error for zero or negative', () {
      expect(ExpenseAmountValidation.validate('0'), isNotNull);
      expect(ExpenseAmountValidation.validate('-5'), isNotNull);
    });

    test('returns error when above max', () {
      expect(
        ExpenseAmountValidation.validate('1000000'),
        contains('999999.99'),
      );
    });

    test('accepts valid integers and decimals', () {
      expect(ExpenseAmountValidation.validate('10'), isNull);
      expect(ExpenseAmountValidation.validate('10.5'), isNull);
      expect(ExpenseAmountValidation.validate('10.55'), isNull);
    });

    test('rejects more than two decimal places', () {
      expect(ExpenseAmountValidation.validate('10.555'), isNotNull);
    });
  });

  group('ExpenseAmountInputFormatter', () {
    const formatter = ExpenseAmountInputFormatter();

    TextEditingValue format(String old, String newText) {
      return formatter.formatEditUpdate(
        TextEditingValue(text: old),
        TextEditingValue(text: newText),
      );
    }

    test('allows digits and decimal', () {
      expect(format('', '12.5').text, '12.5');
    });

    test('rejects letters', () {
      expect(format('', '12a').text, '');
    });

    test('rejects values above max while typing', () {
      expect(format('999999', '9999999').text, '999999');
    });

    test('limits to two decimal places', () {
      expect(format('10.5', '10.555').text, '10.5');
    });
  });
}
