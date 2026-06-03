import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseCategory', () {
    test('apiValue matches enum name', () {
      expect(ExpenseCategory.food.apiValue, 'food');
      expect(ExpenseCategory.bills.apiValue, 'bills');
    });

    test('fromApi parses known values', () {
      expect(ExpenseCategory.fromApi('transport'), ExpenseCategory.transport);
      expect(ExpenseCategory.fromApi('entertainment'),
          ExpenseCategory.entertainment);
    });

    test('fromApi returns other for unknown value', () {
      expect(ExpenseCategory.fromApi('unknown'), ExpenseCategory.other);
    });

    test('label returns human-readable name', () {
      expect(ExpenseCategory.shopping.label, 'Shopping');
      expect(ExpenseCategory.other.label, 'Other');
    });

    test('all API categories are represented', () {
      expect(ExpenseCategory.values.length, 6);
      expect(
        ExpenseCategory.values.map((c) => c.apiValue),
        containsAll([
          'food',
          'transport',
          'entertainment',
          'shopping',
          'bills',
          'other',
        ]),
      );
    });
  });
}
