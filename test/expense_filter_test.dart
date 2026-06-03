import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_list_provider.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/filter_provider.dart';
import 'package:expense_tracker/features/summary/providers/summary_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/provider_container_helper.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('filteredExpensesProvider (category filter)', () {
    test('returns only matching category', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      await container.read(expenseListProvider.future);
      container
          .read(categoryFilterProvider.notifier)
          .setFilter(ExpenseCategory.transport);

      final filtered = container.read(filteredExpensesProvider).value!;

      expect(filtered, isNotEmpty);
      expect(
        filtered.every((e) => e.category == ExpenseCategory.transport),
        isTrue,
      );
    });

    test('returns empty when no expenses match category', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      await container.read(expenseListProvider.future);
      container
          .read(categoryFilterProvider.notifier)
          .setFilter(ExpenseCategory.other);

      final filtered = container.read(filteredExpensesProvider).value!;

      expect(filtered, isEmpty);
    });

    test('returns all when filter cleared', () async {
      final container = createTestContainer();
      addTearDown(container.dispose);

      final all = await container.read(expenseListProvider.future);
      container
          .read(categoryFilterProvider.notifier)
          .setFilter(ExpenseCategory.food);
      container.read(categoryFilterProvider.notifier).clear();

      final filtered = container.read(filteredExpensesProvider).value!;

      expect(filtered.length, all.length);
    });
  });
}
