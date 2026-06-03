import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/expenses/domain/expense_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Expense model', () {
    final testExpense = Expense(
      id: '1',
      amount: 25.50,
      currency: 'USD',
      category: ExpenseCategory.food,
      note: 'Lunch',
      date: DateTime(2024, 1, 15),
      createdAt: DateTime(2024, 1, 15, 12, 0),
    );

    test('fromJson creates correct model', () {
      final json = {
        'id': '1',
        'amount': 25.50,
        'currency': 'USD',
        'category': 'food',
        'note': 'Lunch',
        'date': '2024-01-15',
        'createdAt': '2024-01-15T12:00:00.000',
      };

      final result = Expense.fromJson(json);

      expect(result.id, '1');
      expect(result.amount, 25.50);
      expect(result.category, ExpenseCategory.food);
      expect(result.note, 'Lunch');
    });

    test('toJson produces correct map', () {
      final json = testExpense.toJson();

      expect(json['id'], '1');
      expect(json['amount'], 25.50);
      expect(json['category'], 'food');
      expect(json['note'], 'Lunch');
    });

    test('fromJson handles null note', () {
      final json = {
        'id': '2',
        'amount': 10.0,
        'currency': 'USD',
        'category': 'transport',
        'note': null,
        'date': '2024-01-15',
        'createdAt': '2024-01-15T12:00:00.000',
      };

      final result = Expense.fromJson(json);
      expect(result.note, isNull);
    });

    test('copyWith preserves unchanged fields', () {
      final updated = testExpense.copyWith(amount: 30.0);

      expect(updated.amount, 30.0);
      expect(updated.id, testExpense.id);
      expect(updated.category, testExpense.category);
    });

    test('two expenses with same values are equal', () {
      final a = testExpense.copyWith();
      final b = testExpense.copyWith();
      expect(a, equals(b));
    });

    test('toJson omits note when null', () {
      final noNote = Expense(
        id: '2',
        amount: 10,
        currency: 'USD',
        category: ExpenseCategory.transport,
        date: DateTime(2024, 1, 15),
        createdAt: DateTime(2024, 1, 15),
      );
      expect(noNote.toJson().containsKey('note'), isFalse);
    });
  });

  group('CreateExpenseInput', () {
    test('toJson uses API category string and date-only', () {
      final input = CreateExpenseInput(
        amount: 15,
        currency: 'USD',
        category: ExpenseCategory.bills,
        date: DateTime(2025, 3, 15),
        note: 'Electric',
      );

      final json = input.toJson();

      expect(json['amount'], 15);
      expect(json['currency'], 'USD');
      expect(json['category'], 'bills');
      expect(json['date'], '2025-03-15');
      expect(json['note'], 'Electric');
    });

    test('toJson omits empty note', () {
      final input = CreateExpenseInput(
        amount: 5,
        currency: 'USD',
        category: ExpenseCategory.other,
        date: DateTime(2025, 1, 1),
        note: '',
      );

      expect(input.toJson().containsKey('note'), isFalse);
    });
  });
}
