import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/category_summary.dart';
import '../../expenses/domain/expense_model.dart';
import '../../expenses/presentation/providers/expense_list_provider.dart';
import '../../expenses/presentation/providers/expense_repo_provider.dart';
import '../../expenses/presentation/providers/filter_provider.dart';

final categorySummariesProvider =
    AsyncNotifierProvider<CategorySummariesNotifier, List<CategorySummary>>(
      CategorySummariesNotifier.new,
    );

class CategorySummariesNotifier extends AsyncNotifier<List<CategorySummary>> {
  @override
  Future<List<CategorySummary>> build() async {
    return ref.read(expenseRepositoryProvider).getCategorySummaries();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(expenseRepositoryProvider).getCategorySummaries(),
    );
  }
}

final filteredExpensesProvider = Provider<AsyncValue<List<Expense>>>((ref) {
  final listAsync = ref.watch(expenseListProvider);
  final filter = ref.watch(categoryFilterProvider);
  return listAsync.whenData((expenses) {
    if (filter == null) return expenses;
    return expenses.where((e) => e.category == filter).toList();
  });
});
