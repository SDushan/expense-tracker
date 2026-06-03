import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/expense_model.dart';
import '../../../summary/providers/summary_provider.dart';
import 'expense_repo_provider.dart';

final expenseListProvider =
    AsyncNotifierProvider<ExpenseListNotifier, List<Expense>>(
      ExpenseListNotifier.new,
    );

class ExpenseListNotifier extends AsyncNotifier<List<Expense>> {
  @override
  Future<List<Expense>> build() async {
    return ref.read(expenseRepositoryProvider).getExpenses();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(expenseRepositoryProvider).getExpenses(),
    );
  }
}

final expenseDetailProvider =
    AsyncNotifierProvider.family<ExpenseDetailNotifier, Expense, String>(
      ExpenseDetailNotifier.new,
    );

class ExpenseDetailNotifier extends FamilyAsyncNotifier<Expense, String> {
  @override
  Future<Expense> build(String id) async {
    return ref.read(expenseRepositoryProvider).getExpense(id);
  }
}

final expenseActionsProvider =
    AsyncNotifierProvider<ExpenseActionsNotifier, void>(
      ExpenseActionsNotifier.new,
    );

class ExpenseActionsNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> create(CreateExpenseInput input) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(expenseRepositoryProvider).createExpense(input);
      ref.invalidate(expenseListProvider);
      ref.invalidate(categorySummariesProvider);
    });
    return !state.hasError;
  }

  Future<bool> updateExpense(String id, CreateExpenseInput input) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(expenseRepositoryProvider).updateExpense(id, input);
      ref.invalidate(expenseListProvider);
      ref.invalidate(expenseDetailProvider(id));
      ref.invalidate(categorySummariesProvider);
    });
    return !state.hasError;
  }

  Future<bool> remove(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(expenseRepositoryProvider).deleteExpense(id);
      ref.invalidate(expenseListProvider);
      ref.invalidate(categorySummariesProvider);
    });
    return !state.hasError;
  }
}
