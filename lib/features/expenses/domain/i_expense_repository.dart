import '../../summary/domain/category_summary.dart';
import 'expense_model.dart';

abstract class IExpenseRepository {
  Future<List<Expense>> getExpenses();

  Future<Expense> getExpense(String id);

  Future<Expense> createExpense(CreateExpenseInput input);

  Future<Expense> updateExpense(String id, CreateExpenseInput input);

  Future<void> deleteExpense(String id);

  Future<List<CategorySummary>> getCategorySummaries();
}
