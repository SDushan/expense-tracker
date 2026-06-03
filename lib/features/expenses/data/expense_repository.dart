import '../../summary/domain/category_summary.dart';
import '../domain/expense_model.dart';
import '../domain/i_expense_repository.dart';
import 'mock_expense_service.dart';

class ExpenseRepository implements IExpenseRepository {
  ExpenseRepository(this._api);

  final MockExpenseService _api;

  @override
  Future<List<Expense>> getExpenses() => _api.fetchExpenses();

  @override
  Future<Expense> getExpense(String id) => _api.fetchExpense(id);

  @override
  Future<Expense> createExpense(CreateExpenseInput input) =>
      _api.createExpense(input);

  @override
  Future<Expense> updateExpense(String id, CreateExpenseInput input) =>
      _api.updateExpense(id, input);

  @override
  Future<void> deleteExpense(String id) => _api.deleteExpense(id);

  @override
  Future<List<CategorySummary>> getCategorySummaries() =>
      _api.fetchCategorySummaries();
}
