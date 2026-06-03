import 'package:flutter/material.dart';

import '../../../../shared/utils/formatters.dart';
import '../../domain/expense_model.dart';
import '../utils/category_ui.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onTap});

  final Expense expense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = categoryColor(expense.category, scheme);

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.2),
        child: Icon(categoryIcon(expense.category), color: color, size: 22),
      ),
      title: Text(
        expense.note?.isNotEmpty == true
            ? expense.note!
            : expense.category.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text('${expense.category.label} · ${formatDate(expense.date)}'),
      trailing: Text(
        formatAmount(expense.amount, currency: expense.currency),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
