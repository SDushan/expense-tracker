import 'package:expense_tracker/features/expenses/data/mock_expense_service.dart';
import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/expenses/domain/expense_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('createExpense matches API contract fields', () async {
    final api = MockExpenseService(latency: Duration.zero);

    final expense = await api.createExpense(
      CreateExpenseInput(
        amount: 9.99,
        currency: 'USD',
        category: ExpenseCategory.food,
        note: 'Snack',
        date: DateTime(2025, 6, 1),
      ),
    );

    final json = expense.toJson();
    expect(json['id'], isA<String>());
    expect(json['amount'], 9.99);
    expect(json['currency'], 'USD');
    expect(json['category'], 'food');
    expect(json['note'], 'Snack');
    expect(json['date'], '2025-06-01');
    expect(json['createdAt'], isA<String>());
  });

  test('category summaries include percentage', () async {
    final api = MockExpenseService(latency: Duration.zero);
    final summaries = await api.fetchCategorySummaries();

    expect(summaries, isNotEmpty);
    final totalPercent =
        summaries.fold<double>(0, (s, item) => s + item.percentage);
    expect(totalPercent, closeTo(100, 0.01));
  });
}
