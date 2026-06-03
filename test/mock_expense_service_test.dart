import 'package:expense_tracker/features/expenses/data/mock_expense_service.dart';
import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/expenses/domain/expense_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late MockExpenseService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = MockExpenseService(latency: Duration.zero);
  });

  group('MockExpenseService', () {
    test('fetchExpenses returns non-empty sorted list', () async {
      final result = await service.fetchExpenses();

      expect(result, isNotEmpty);
      for (var i = 0; i < result.length - 1; i++) {
        expect(
          result[i].date.isAfter(result[i + 1].date) ||
              result[i].date.isAtSameMomentAs(result[i + 1].date),
          isTrue,
        );
      }
    });

    test('createExpense matches API contract fields', () async {
      final expense = await service.createExpense(
        CreateExpenseInput(
          amount: 9.99,
          currency: 'USD',
          category: ExpenseCategory.food,
          note: 'Snack',
          date: DateTime(2025, 6, 1),
        ),
      );

      final json = expense.toJson();
      expect(json['id'], isA<String>());
      expect(json['amount'], 9.99);
      expect(json['currency'], 'USD');
      expect(json['category'], 'food');
      expect(json['note'], 'Snack');
      expect(json['date'], '2025-06-01');
      expect(json['createdAt'], isA<String>());
    });

    test('createExpense increases list length', () async {
      final before = (await service.fetchExpenses()).length;
      await service.createExpense(
        CreateExpenseInput(
          amount: 99.9,
          currency: 'USD',
          category: ExpenseCategory.other,
          note: 'Test',
          date: DateTime.now(),
        ),
      );
      final after = (await service.fetchExpenses()).length;
      expect(after, before + 1);
    });

    test('fetchExpense returns expense by id', () async {
      final expenses = await service.fetchExpenses();
      final fetched = await service.fetchExpense(expenses.first.id);

      expect(fetched.id, expenses.first.id);
    });

    test('fetchExpense with unknown id throws MockApiException', () async {
      expect(
        service.fetchExpense('missing-id'),
        throwsA(
          isA<MockApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });

    test('updateExpense changes amount and preserves id', () async {
      final expenses = await service.fetchExpenses();
      final original = expenses.first;

      final updated = await service.updateExpense(
        original.id,
        CreateExpenseInput(
          amount: 77.77,
          currency: 'USD',
          category: ExpenseCategory.shopping,
          date: DateTime(2025, 4, 1),
        ),
      );

      expect(updated.id, original.id);
      expect(updated.amount, 77.77);
      expect(updated.category, ExpenseCategory.shopping);
      expect(updated.createdAt, original.createdAt);
    });

    test('updateExpense with unknown id throws MockApiException', () async {
      expect(
        service.updateExpense(
          'missing',
          CreateExpenseInput(
            amount: 1,
            currency: 'USD',
            category: ExpenseCategory.other,
            date: DateTime(2025, 1, 1),
          ),
        ),
        throwsA(isA<MockApiException>()),
      );
    });

    test('deleteExpense removes correct item', () async {
      final expenses = await service.fetchExpenses();
      final idToDelete = expenses.first.id;
      await service.deleteExpense(idToDelete);
      final updated = await service.fetchExpenses();
      expect(updated.any((e) => e.id == idToDelete), isFalse);
    });

    test('deleteExpense with unknown id throws MockApiException', () async {
      expect(
        service.deleteExpense('non-existent-id'),
        throwsA(isA<MockApiException>()),
      );
    });

    test('fetchCategorySummaries percentages sum to ~100', () async {
      final summaries = await service.fetchCategorySummaries();
      final totalPercent =
          summaries.fold<double>(0, (s, e) => s + e.percentage);

      expect(summaries, isNotEmpty);
      expect(totalPercent, closeTo(100, 0.01));
    });

    test('persists data across service instances', () async {
      final prefs = await SharedPreferences.getInstance();
      final first = MockExpenseService(prefs: prefs, latency: Duration.zero);
      final created = await first.createExpense(
        CreateExpenseInput(
          amount: 1,
          currency: 'USD',
          category: ExpenseCategory.bills,
          date: DateTime(2025, 1, 1),
        ),
      );

      final second = MockExpenseService(prefs: prefs, latency: Duration.zero);
      final expenses = await second.fetchExpenses();

      expect(expenses.any((e) => e.id == created.id), isTrue);
    });
  });
}
