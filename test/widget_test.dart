import 'package:expense_tracker/app.dart';
import 'package:expense_tracker/features/expenses/data/mock_expense_service.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_repo_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows expense list tab', (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          mockExpenseServiceProvider.overrideWith(
            (ref) => MockExpenseService(
              prefs: ref.watch(sharedPreferencesProvider),
              latency: Duration.zero,
            ),
          ),
        ],
        child: const ExpenseTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
