import 'package:flutter/material.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/utils/date_utils.dart';

import '../models/transaction.dart';
import '../providers/transactions_notifier.dart';

class PdfStubScreen extends StatelessWidget {
  const PdfStubScreen({
    super.key,
    required this.transactions,
    required this.filters,
    required this.generatedAt,
  });

  final List<Transaction> transactions;
  final TransactionsFilterState filters;
  final DateTime generatedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalEarned = transactions
        .where((transaction) => transaction.type == TransactionType.earn)
        .fold<int>(0, (sum, transaction) => sum + transaction.points);
    final totalSpent = transactions
        .where((transaction) => transaction.type == TransactionType.spend)
        .fold<int>(0, (sum, transaction) => sum + transaction.points);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          'PDF export stub',
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.secondary,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: AppColors.outline, width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 48,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Export not implemented yet',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This screen is a placeholder for the future PDF generator. It previews the current filtered transaction set and metadata only.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _MetaChip(label: 'Items: ${transactions.length}'),
                            _MetaChip(label: 'Earned: +$totalEarned'),
                            _MetaChip(label: 'Spent: -$totalSpent'),
                            _MetaChip(
                              label:
                                  'Generated: ${DateUtilsX.compactDateLabel(generatedAt)}',
                            ),
                            _MetaChip(
                              label: 'Filter: ${_filterLabel(filters)}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: AppColors.outline, width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Preview data',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (transactions.isEmpty)
                          Text(
                            'No transactions were available for the selected filters.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          )
                        else
                          ...transactions
                              .take(6)
                              .map(
                                (transaction) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _PreviewRow(transaction: transaction),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _filterLabel(TransactionsFilterState filters) {
  final typeLabel = switch (filters.type) {
    TransactionType.earn => 'Earn',
    TransactionType.spend => 'Spend',
    TransactionType.adjustment => 'Adjust',
    null => 'All',
  };

  final range = filters.dateRange;
  if (range == null) {
    return typeLabel;
  }

  final start = DateUtilsX.compactDateLabel(range.start);
  final end = DateUtilsX.compactDateLabel(range.end);
  return '$typeLabel $start-$end';
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: AppColors.secondary),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sign = transaction.type == TransactionType.spend ? '-' : '+';
    return Row(
      children: [
        Icon(
          transaction.type == TransactionType.spend
              ? Icons.remove_circle_outline_rounded
              : transaction.type == TransactionType.adjustment
              ? Icons.tune_rounded
              : Icons.add_circle_outline_rounded,
          color: transaction.type == TransactionType.spend
              ? AppColors.primary
              : AppColors.secondary,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.description,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                transaction.merchantName ??
                    transaction.referenceCode ??
                    'No reference',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$sign${transaction.points}',
          style: theme.textTheme.titleSmall?.copyWith(
            color: transaction.type == TransactionType.spend
                ? AppColors.primary
                : AppColors.secondary,
          ),
        ),
      ],
    );
  }
}
