import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/expense_category.dart';

final categoryFilterProvider =
    NotifierProvider<CategoryFilterNotifier, ExpenseCategory?>(
      CategoryFilterNotifier.new,
    );

class CategoryFilterNotifier extends Notifier<ExpenseCategory?> {
  @override
  ExpenseCategory? build() => null;

  void setFilter(ExpenseCategory? category) => state = category;

  void clear() => state = null;
}
