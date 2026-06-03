import 'package:expense_tracker/features/expenses/data/expense_repository.dart';
import 'package:expense_tracker/features/expenses/data/mock_expense_service.dart';
import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/expenses/domain/expense_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ExpenseRepository repository;

  setUp(() {
    repository = ExpenseRepository(MockExpenseService(latency: Duration.zero));
  });

  test('getExpenses delegates to mock service', () async {
    final expenses = await repository.getExpenses();
    expect(expenses, isNotEmpty);
  });

  test('createExpense returns created expense', () async {
    final created = await repository.createExpense(
      CreateExpenseInput(
        amount: 4.50,
        currency: 'USD',
        category: ExpenseCategory.food,
        note: 'Coffee',
        date: DateTime(2025, 1, 15),
      ),
    );

    expect(created.amount, 4.50);
    expect(created.category, ExpenseCategory.food);
    expect(created.note, 'Coffee');
  });

  test('getExpense returns expense by id', () async {
    final expenses = await repository.getExpenses();
    final first = expenses.first;

    final fetched = await repository.getExpense(first.id);

    expect(fetched.id, first.id);
    expect(fetched.amount, first.amount);
  });

  test('updateExpense updates fields', () async {
    final expenses = await repository.getExpenses();
    final target = expenses.first;

    final updated = await repository.updateExpense(
      target.id,
      CreateExpenseInput(
        amount: 99,
        currency: 'USD',
        category: ExpenseCategory.bills,
        date: DateTime(2025, 2, 1),
      ),
    );

    expect(updated.id, target.id);
    expect(updated.amount, 99);
    expect(updated.category, ExpenseCategory.bills);
  });

  test('deleteExpense removes item', () async {
    final expenses = await repository.getExpenses();
    final id = expenses.first.id;

    await repository.deleteExpense(id);
    final after = await repository.getExpenses();

    expect(after.any((e) => e.id == id), isFalse);
  });

  test('getCategorySummaries returns non-empty breakdown', () async {
    final summaries = await repository.getCategorySummaries();

    expect(summaries, isNotEmpty);
    expect(summaries.first.count, greaterThan(0));
    expect(summaries.first.total, greaterThan(0));
  });
}
