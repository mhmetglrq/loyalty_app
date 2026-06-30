import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/shimmer_loader.dart';

import '../models/transaction.dart';
import '../providers/transactions_notifier.dart';
import 'pdf_stub_screen.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  static const double _screenPadding = 20;
  static const double _contentMaxWidth = 840;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 220) {
      unawaited(ref.read(transactionsNotifierProvider.notifier).loadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsNotifierProvider);
    final filters = ref.watch(transactionsFilterProvider);
    final notifier = ref.read(transactionsNotifierProvider.notifier);
    final filterNotifier = ref.read(transactionsFilterProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          'Transactions',
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.secondary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            onPressed: transactionsAsync.valueOrNull == null
                ? null
                : () {
                    final state = transactionsAsync.valueOrNull!;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PdfStubScreen(
                          transactions: state.visibleTransactions,
                          filters: filters,
                          generatedAt: DateTime.now(),
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.picture_as_pdf_rounded),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              unawaited(notifier.refresh());
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: transactionsAsync.when(
          loading: () => const _TransactionsLoading(
            screenPadding: _screenPadding,
            contentMaxWidth: _contentMaxWidth,
          ),
          error: (error, stackTrace) {
            return _TransactionsError(
              message: error.toString(),
              onRetry: () {
                unawaited(notifier.refresh());
              },
            );
          },
          data: (state) {
            return RefreshIndicator(
              color: AppColors.secondary,
              onRefresh: notifier.refresh,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _contentMaxWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            _screenPadding,
                            16,
                            _screenPadding,
                            0,
                          ),
                          child: _HeaderSummary(
                            totalCount: state.totalFilteredCount,
                            visibleCount: state.visibleTransactions.length,
                            hasFilters: filters.hasFilters,
                            lastSyncedAt: state.lastSyncedAt,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              _screenPadding,
                              16,
                              _screenPadding,
                              0,
                            ),
                            child: ErrorBanner(
                              title: 'Transactions refresh issue',
                              message: state.errorMessage!,
                              actionLabel: 'Dismiss',
                              onAction: notifier.dismissError,
                              onDismiss: notifier.dismissError,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _contentMaxWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            _screenPadding,
                            16,
                            _screenPadding,
                            0,
                          ),
                          child: _FiltersRow(
                            filters: filters,
                            onTypeSelected: filterNotifier.selectType,
                            onDateRangeSelected: () async {
                              final selectedRange = await _pickDateRange(
                                context,
                                initialRange: filters.dateRange,
                              );
                              if (!context.mounted) {
                                return;
                              }
                              filterNotifier.selectDateRange(selectedRange);
                            },
                            onClear: filterNotifier.clear,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  if (state.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _TransactionsEmptyState(
                        onClearFilters: filters.hasFilters
                            ? filterNotifier.clear
                            : null,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        _screenPadding,
                        0,
                        _screenPadding,
                        24,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= state.visibleTransactions.length) {
                              return state.hasMore
                                  ? const _LoadMoreIndicator()
                                  : const SizedBox.shrink();
                            }

                            final transaction =
                                state.visibleTransactions[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _TransactionCard(transaction: transaction),
                            );
                          },
                          childCount:
                              state.visibleTransactions.length +
                              (state.hasMore ? 1 : 0),
                        ),
                      ),
                    ),
                  if (state.isRefreshing || state.isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: _TransactionsSkeletonFooter(),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<DateTimeRange?> _pickDateRange(
    BuildContext context, {
    required DateTimeRange? initialRange,
  }) {
    return showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: initialRange,
      helpText: 'Filter transactions',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              secondary: AppColors.secondary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

class _HeaderSummary extends StatelessWidget {
  const _HeaderSummary({
    required this.totalCount,
    required this.visibleCount,
    required this.hasFilters,
    required this.lastSyncedAt,
  });

  final int totalCount;
  final int visibleCount;
  final bool hasFilters;
  final DateTime lastSyncedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.secondary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Transaction history',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                if (hasFilters)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Text(
                      'Filtered',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$visibleCount of $totalCount transactions shown',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last synced ${_timeLabel(lastSyncedAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeLabel(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hour:$minute';
  }
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow({
    required this.filters,
    required this.onTypeSelected,
    required this.onDateRangeSelected,
    required this.onClear,
  });

  final TransactionsFilterState filters;
  final ValueChanged<TransactionType?> onTypeSelected;
  final Future<void> Function() onDateRangeSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              selected: filters.type == null,
              label: const Text('All'),
              onSelected: (_) => onTypeSelected(null),
            ),
            FilterChip(
              selected: filters.type == TransactionType.earn,
              label: const Text('Earn'),
              onSelected: (_) => onTypeSelected(TransactionType.earn),
            ),
            FilterChip(
              selected: filters.type == TransactionType.spend,
              label: const Text('Spend'),
              onSelected: (_) => onTypeSelected(TransactionType.spend),
            ),
            FilterChip(
              selected: filters.type == TransactionType.adjustment,
              label: const Text('Adjust'),
              onSelected: (_) => onTypeSelected(TransactionType.adjustment),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  unawaited(onDateRangeSelected());
                },
                icon: const Icon(Icons.date_range_rounded),
                label: Text(_dateLabel(filters.dateRange)),
              ),
            ),
            if (filters.hasFilters) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: onClear,
                child: Text(
                  'Clear',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  String _dateLabel(DateTimeRange? range) {
    if (range == null) {
      return 'Date range';
    }

    String format(DateTime dateTime) =>
        '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
    return '${format(range.start)} - ${format(range.end)}';
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSpend = transaction.type == TransactionType.spend;
    final isAdjustment = transaction.type == TransactionType.adjustment;
    final accentColor = isSpend
        ? AppColors.primary
        : isAdjustment
        ? theme.colorScheme.onSurfaceVariant
        : AppColors.secondary;
    final sign = isSpend ? '-' : '+';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSpend
                      ? AppColors.primaryContainer
                      : AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accentColor),
                ),
                child: Icon(
                  isSpend
                      ? Icons.remove_circle_outline_rounded
                      : isAdjustment
                      ? Icons.tune_rounded
                      : Icons.add_circle_outline_rounded,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            transaction.description,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _PointsBadge(
                          label: '$sign${transaction.points}',
                          color: accentColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      transaction.merchantName ??
                          transaction.referenceCode ??
                          'No reference',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MiniMeta(
                          icon: Icons.schedule_rounded,
                          label: _formatDate(transaction.createdAt),
                        ),
                        if (transaction.balanceAfter != null)
                          _MiniMeta(
                            icon: Icons.account_balance_wallet_rounded,
                            label: 'Balance ${transaction.balanceAfter}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }
}

class _PointsBadge extends StatelessWidget {
  const _PointsBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}

class _MiniMeta extends StatelessWidget {
  const _MiniMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 4, bottom: 16),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
    );
  }
}

class _TransactionsSkeletonFooter extends StatelessWidget {
  const _TransactionsSkeletonFooter();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        ShimmerCard(height: 96),
        SizedBox(height: 12),
        ShimmerCard(height: 96),
      ],
    );
  }
}

class _TransactionsLoading extends StatelessWidget {
  const _TransactionsLoading({
    required this.screenPadding,
    required this.contentMaxWidth,
  });

  final double screenPadding;
  final double contentMaxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: contentMaxWidth),
        child: ListView(
          padding: EdgeInsets.fromLTRB(screenPadding, 16, screenPadding, 24),
          children: const [
            ShimmerCard(height: 120),
            SizedBox(height: 16),
            ShimmerCard(height: 68),
            SizedBox(height: 12),
            ShimmerCard(height: 68),
            SizedBox(height: 12),
            ShimmerCard(height: 68),
            SizedBox(height: 12),
            ShimmerCard(height: 68),
          ],
        ),
      ),
    );
  }
}

class _TransactionsError extends StatelessWidget {
  const _TransactionsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load transactions',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _TransactionsEmptyState extends StatelessWidget {
  const _TransactionsEmptyState({required this.onClearFilters});

  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_rounded,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions found',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try clearing the filters or check back later after earning or spending points.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (onClearFilters != null)
              OutlinedButton(
                onPressed: onClearFilters,
                child: const Text('Clear filters'),
              )
            else
              FilledButton(onPressed: () {}, child: const Text('Refresh')),
          ],
        ),
      ),
    );
  }
}
