import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/expenses/domain/expense_model.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_list_provider.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/filter_provider.dart';
import 'package:expense_tracker/features/summary/providers/summary_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/provider_container_helper.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('expenseListProvider', () {
    test('loads seed expenses', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final expenses = await container.read(expenseListProvider.future);

      expect(expenses, isNotEmpty);
      expect(expenses.first.amount, greaterThan(0));
    });

    test('refresh reloads list after create', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final before = (await container.read(expenseListProvider.future)).length;
      await container.read(expenseActionsProvider.notifier).create(
            CreateExpenseInput(
              amount: 5,
              currency: 'USD',
              category: ExpenseCategory.other,
              date: DateTime(2025, 1, 1),
            ),
          );
      await container.read(expenseListProvider.notifier).refresh();
      final after = container.read(expenseListProvider).value!;

      expect(after.length, before + 1);
    });
  });

  group('categoryFilterProvider', () {
    test('starts with no filter', () {
      final container = createTestContainer();
      addTearDown(container.dispose);

      expect(container.read(categoryFilterProvider), isNull);
    });

    test('setFilter updates state', () {
      final container = createTestContainer();
      addTearDown(container.dispose);

      container
          .read(categoryFilterProvider.notifier)
          .setFilter(ExpenseCategory.food);

      expect(container.read(categoryFilterProvider), ExpenseCategory.food);
    });

    test('clear resets filter', () {
      final container = createTestContainer();
      addTearDown(container.dispose);

      container
          .read(categoryFilterProvider.notifier)
          .setFilter(ExpenseCategory.bills);
      container.read(categoryFilterProvider.notifier).clear();

      expect(container.read(categoryFilterProvider), isNull);
    });
  });

  group('filteredExpensesProvider', () {
    test('returns only expenses matching category filter', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      await container.read(expenseListProvider.future);
      container
          .read(categoryFilterProvider.notifier)
          .setFilter(ExpenseCategory.food);

      final filtered = container.read(filteredExpensesProvider).value!;

      expect(filtered, isNotEmpty);
      expect(filtered.every((e) => e.category == ExpenseCategory.food), isTrue);
    });

    test('returns all expenses when filter is null', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final all = await container.read(expenseListProvider.future);
      final filtered = container.read(filteredExpensesProvider).value!;

      expect(filtered.length, all.length);
    });
  });

  group('expenseActionsProvider', () {
    test('create returns true and invalidates list', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final ok = await container.read(expenseActionsProvider.notifier).create(
            CreateExpenseInput(
              amount: 12,
              currency: 'USD',
              category: ExpenseCategory.shopping,
              date: DateTime(2025, 3, 1),
            ),
          );

      expect(ok, isTrue);
      expect(container.read(expenseActionsProvider).hasError, isFalse);
    });

    test('remove returns true and decreases list size', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final expenses = await container.read(expenseListProvider.future);
      final id = expenses.first.id;
      final ok =
          await container.read(expenseActionsProvider.notifier).remove(id);

      expect(ok, isTrue);
      final updated = await container.read(expenseListProvider.future);
      expect(updated.any((e) => e.id == id), isFalse);
    });
  });

  group('categorySummariesProvider', () {
    test('loads summaries with percentages near 100', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final summaries =
          await container.read(categorySummariesProvider.future);
      final totalPercent =
          summaries.fold<double>(0, (s, e) => s + e.percentage);

      expect(summaries, isNotEmpty);
      expect(totalPercent, closeTo(100, 0.01));
    });
  });
}
