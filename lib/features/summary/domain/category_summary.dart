import 'package:equatable/equatable.dart';

import '../../expenses/domain/expense_category.dart';

/// Per-category summary matching the API contract.
class CategorySummary extends Equatable {
  const CategorySummary({
    required this.category,
    required this.total,
    required this.count,
    required this.percentage,
  });

  final ExpenseCategory category;
  final double total;
  final int count;
  final double percentage;

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      category: ExpenseCategory.fromApi(json['category'] as String),
      total: (json['total'] as num).toDouble(),
      count: json['count'] as int,
      percentage: (json['percentage'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'category': category.apiValue,
        'total': total,
        'count': count,
        'percentage': percentage,
      };

  @override
  List<Object?> get props => [category, total, count, percentage];
}
