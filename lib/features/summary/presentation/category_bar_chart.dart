import 'package:flutter/material.dart';

import '../domain/category_summary.dart';
import '../../expenses/presentation/utils/category_ui.dart';
import '../../../shared/utils/formatters.dart';

class CategoryBarChart extends StatelessWidget {
  const CategoryBarChart({super.key, required this.summaries});

  final List<CategorySummary> summaries;

  @override
  Widget build(BuildContext context) {
    if (summaries.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxTotal = summaries
        .map((s) => s.total)
        .reduce((a, b) => a > b ? a : b);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (final summary in summaries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      categoryIcon(summary.category),
                      size: 18,
                      color: categoryColor(summary.category, scheme),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        summary.category.label,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      formatAmount(summary.total),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: maxTotal == 0 ? 0 : summary.total / maxTotal,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: categoryColor(summary.category, scheme),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${summary.count} · ${formatPercentage(summary.percentage)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
