import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/error_state_widget.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/summary_provider.dart';
import 'category_bar_chart.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(categorySummariesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(categorySummariesProvider.notifier).refresh(),
          ),
        ],
      ),
      body: summariesAsync.when(
        loading: () => const LoadingShimmer(itemCount: 5),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.read(categorySummariesProvider.notifier).refresh(),
        ),
        data: (summaries) {
          if (summaries.isEmpty) {
            return const Center(child: Text('No summary data yet'));
          }

          final grandTotal = summaries.fold<double>(
            0,
            (s, item) => s + item.total,
          );
          final totalCount = summaries.fold<int>(
            0,
            (s, item) => s + item.count,
          );

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(categorySummariesProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total spent',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        Text(
                          formatAmount(grandTotal),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text('$totalCount expenses across categories'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'By category',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                CategoryBarChart(summaries: summaries),
              ],
            ),
          );
        },
      ),
    );
  }
}
