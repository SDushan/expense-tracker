import 'package:flutter/material.dart';

import '../../domain/expense_category.dart';

IconData categoryIcon(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.food:
      return Icons.restaurant;
    case ExpenseCategory.transport:
      return Icons.directions_car;
    case ExpenseCategory.entertainment:
      return Icons.movie;
    case ExpenseCategory.shopping:
      return Icons.shopping_bag;
    case ExpenseCategory.bills:
      return Icons.receipt;
    case ExpenseCategory.other:
      return Icons.more_horiz;
  }
}

Color categoryColor(ExpenseCategory category, ColorScheme scheme) {
  switch (category) {
    case ExpenseCategory.food:
      return const Color(0xFFE57373);
    case ExpenseCategory.transport:
      return const Color(0xFF64B5F6);
    case ExpenseCategory.entertainment:
      return const Color(0xFFBA68C8);
    case ExpenseCategory.shopping:
      return const Color(0xFFFFB74D);
    case ExpenseCategory.bills:
      return const Color(0xFF81C784);
    case ExpenseCategory.other:
      return scheme.outline;
  }
}
