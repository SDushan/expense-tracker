import 'package:expense_tracker/features/expenses/data/expense_repository.dart';
import 'package:expense_tracker/features/expenses/data/mock_expense_service.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_repo_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds a [ProviderContainer] wired to an in-memory mock API.
ProviderContainer createTestContainer({SharedPreferences? prefs}) {
  final service = MockExpenseService(prefs: prefs, latency: Duration.zero);
  return ProviderContainer(
    overrides: [
      if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
      mockExpenseServiceProvider.overrideWithValue(service),
      expenseRepositoryProvider.overrideWithValue(ExpenseRepository(service)),
    ],
  );
}
