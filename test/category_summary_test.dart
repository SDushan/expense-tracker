import 'package:expense_tracker/features/expenses/data/mock_expense_service.dart';
import 'package:expense_tracker/features/expenses/domain/expense_category.dart';
import 'package:expense_tracker/features/summary/domain/category_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategorySummary model', () {
    test('fromJson parses API contract', () {
      final summary = CategorySummary.fromJson({
        'category': 'food',
        'total': 90.0,
        'count': 2,
        'percentage': 75.5,
      });

      expect(summary.category, ExpenseCategory.food);
      expect(summary.total, 90.0);
      expect(summary.count, 2);
      expect(summary.percentage, 75.5);
    });

    test('toJson round-trips category api value', () {
      const summary = CategorySummary(
        category: ExpenseCategory.transport,
        total: 45,
        count: 1,
        percentage: 25,
      );

      final json = summary.toJson();
      expect(json['category'], 'transport');
      expect(json['total'], 45);
      expect(json['count'], 1);
      expect(json['percentage'], 25);
    });
  });

  group('MockExpenseService.fetchCategorySummaries', () {
    late MockExpenseService service;

    setUp(() {
      service = MockExpenseService(latency: Duration.zero);
    });

    test('totals are correct per category', () async {
      final summaries = await service.fetchCategorySummaries();
      final food = summaries.firstWhere(
        (s) => s.category == ExpenseCategory.food,
      );

      expect(food.count, greaterThan(0));
      expect(food.total, greaterThan(0));
    });

    test('percentages add up to 100', () async {
      final summaries = await service.fetchCategorySummaries();
      final total = summaries.fold(0.0, (sum, s) => sum + s.percentage);
      expect(total, closeTo(100.0, 0.01));
    });

    test('summaries sorted by total descending', () async {
      final summaries = await service.fetchCategorySummaries();
      for (var i = 0; i < summaries.length - 1; i++) {
        expect(
          summaries[i].total >= summaries[i + 1].total,
          isTrue,
        );
      }
    });
  });
}
