import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/expense_repository.dart';
import '../../data/mock_expense_service.dart';
import '../../domain/i_expense_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'Override sharedPreferencesProvider in main() after '
    'SharedPreferences.getInstance()',
  );
});

final mockExpenseServiceProvider = Provider<MockExpenseService>((ref) {
  return MockExpenseService(prefs: ref.watch(sharedPreferencesProvider));
});

final expenseRepositoryProvider = Provider<IExpenseRepository>((ref) {
  return ExpenseRepository(ref.watch(mockExpenseServiceProvider));
});
