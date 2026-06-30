import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/shimmer_loader.dart';

import '../models/reward.dart';
import '../providers/rewards_notifier.dart';
import 'reward_detail_screen.dart';

const double _rewardsScreenPadding = 20;
const double _rewardsContentMaxWidth = 840;

class RewardsCatalogScreen extends ConsumerStatefulWidget {
  const RewardsCatalogScreen({super.key});

  @override
  ConsumerState<RewardsCatalogScreen> createState() =>
      _RewardsCatalogScreenState();
}

class _RewardsCatalogScreenState extends ConsumerState<RewardsCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(rewardsFilterProvider).query;
    _searchController.addListener(_syncQuery);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_syncQuery)
      ..dispose();
    super.dispose();
  }

  void _syncQuery() {
    ref
        .read(rewardsFilterProvider.notifier)
        .updateQuery(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(rewardsNotifierProvider);
    final filter = ref.watch(rewardsFilterProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          'Rewards Catalog',
          style: textTheme.titleLarge?.copyWith(color: AppColors.secondary),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () =>
                ref.read(rewardsNotifierProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: catalogAsync.when(
          loading: () =>
              _RewardsCatalogLoading(searchController: _searchController),
          error: (error, stackTrace) {
            final message = error.toString();
            return _RewardsCatalogError(
              message: message,
              onRetry: () =>
                  ref.read(rewardsNotifierProvider.notifier).refresh(),
            );
          },
          data: (state) {
            final colorScheme = Theme.of(context).colorScheme;
            final visibleRewards = state.rewards
                .where(filter.matches)
                .toList(growable: false);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: _rewardsContentMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _rewardsScreenPadding,
                        8,
                        _rewardsScreenPadding,
                        0,
                      ),
                      child: _BalanceHeader(
                        balance: state.balance,
                        loadingRewardId: state.redeemingRewardId,
                        errorMessage: state.errorMessage,
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _rewardsScreenPadding,
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'Search rewards',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _rewardsScreenPadding,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: _rewardFilters.length,
                        separatorBuilder: (context, separatorIndex) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = _rewardFilters[index];
                          final selected = filter.category == category;
                          return FilterChip(
                            selected: selected,
                            label: Text(_categoryLabel(category)),
                            onSelected: (_) => ref
                                .read(rewardsFilterProvider.notifier)
                                .selectCategory(category),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: visibleRewards.isEmpty
                          ? _RewardsEmptyState(
                              onClearFilters: () {
                                ref
                                    .read(rewardsFilterProvider.notifier)
                                    .clear();
                                _searchController.clear();
                              },
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final columns = constraints.maxWidth >= 720
                                    ? 3
                                    : 2;
                                return GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    _rewardsScreenPadding,
                                    0,
                                    _rewardsScreenPadding,
                                    24,
                                  ),
                                  itemCount: visibleRewards.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                        childAspectRatio: 0.72,
                                      ),
                                  itemBuilder: (context, index) {
                                    final reward = visibleRewards[index];
                                    return _RewardCard(
                                      reward: reward,
                                      points: state.balance,
                                      canRedeem: state.canRedeem(reward),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => RewardDetailScreen(
                                              reward: reward,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

final List<RewardCategory?> _rewardFilters = <RewardCategory?>[
  null,
  RewardCategory.gift,
  RewardCategory.discount,
  RewardCategory.voucher,
  RewardCategory.experience,
];

class _BalanceHeader extends StatelessWidget {
  const _BalanceHeader({
    required this.balance,
    required this.loadingRewardId,
    required this.errorMessage,
    required this.colorScheme,
  });

  final int balance;
  final String? loadingRewardId;
  final String? errorMessage;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your points',
          style: textTheme.labelLarge?.copyWith(color: AppColors.secondary),
        ),
        const SizedBox(height: 8),
        Text(
          '$balance',
          style: textTheme.displaySmall?.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          loadingRewardId == null
              ? 'Redeem rewards, vouchers, and exclusive experiences.'
              : 'Redeeming ${loadingRewardId!}...',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 16),
          ErrorBanner(title: 'Rewards refresh issue', message: errorMessage!),
        ],
      ],
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.reward,
    required this.points,
    required this.canRedeem,
    required this.onTap,
  });

  final Reward reward;
  final int points;
  final bool canRedeem;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Hero(
      tag: 'reward-thumb-${reward.id}',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.outline, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          gradient: _categoryGradient(reward.category),
                        ),
                        child: const SizedBox.expand(),
                      ),
                      Center(
                        child: Icon(
                          _categoryIcon(reward.category),
                          color: AppColors.onPrimary,
                          size: 44,
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: _PointsBadge(points: reward.pointsCost),
                      ),
                      Positioned(
                        left: 10,
                        top: 10,
                        child: _CategoryPill(
                          label: _categoryLabel(reward.category),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reward.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          reward.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(
                              canRedeem
                                  ? Icons.lock_open_rounded
                                  : Icons.lock_rounded,
                              size: 16,
                              color: canRedeem
                                  ? AppColors.secondary
                                  : AppColors.outline,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                canRedeem
                                    ? 'Available now'
                                    : points < reward.pointsCost
                                    ? 'Need ${reward.pointsCost - points} more'
                                    : 'Locked',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(
                                  color: canRedeem
                                      ? AppColors.secondary
                                      : Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PointsBadge extends StatelessWidget {
  const _PointsBadge({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Text(
        '$points pts',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: AppColors.onSurface),
      ),
    );
  }
}

class _RewardsEmptyState extends StatelessWidget {
  const _RewardsEmptyState({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No rewards found',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different filter or search term.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onClearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardsCatalogError extends StatelessWidget {
  const _RewardsCatalogError({required this.message, required this.onRetry});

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
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Catalog unavailable',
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

class _RewardsCatalogLoading extends StatelessWidget {
  const _RewardsCatalogLoading({required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _rewardsContentMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _rewardsScreenPadding,
              ),
              child: TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  labelText: 'Search rewards',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: _rewardsScreenPadding,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: _rewardFilters.length,
                separatorBuilder: (context, separatorIndex) =>
                    const SizedBox(width: 8),
                itemBuilder: (context, index) => const _ChipSkeleton(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 720 ? 3 : 2;
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      _rewardsScreenPadding,
                      0,
                      _rewardsScreenPadding,
                      24,
                    ),
                    itemCount: 6,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) =>
                        const _RewardSkeletonCard(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipSkeleton extends StatelessWidget {
  const _ChipSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        width: 86,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
      ),
    );
  }
}

class _RewardSkeletonCard extends StatelessWidget {
  const _RewardSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                ),
              ),
            ),
            const Expanded(
              flex: 5,
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLine(width: 96, height: 14),
                    SizedBox(height: 8),
                    ShimmerLine(height: 12),
                    SizedBox(height: 8),
                    ShimmerLine(width: 72, height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(RewardCategory? category) {
  return switch (category) {
    null => 'All',
    RewardCategory.gift => 'Gifts',
    RewardCategory.discount => 'Discounts',
    RewardCategory.voucher => 'Vouchers',
    RewardCategory.experience => 'Experiences',
  };
}

IconData _categoryIcon(RewardCategory category) {
  return switch (category) {
    RewardCategory.gift => Icons.card_giftcard_rounded,
    RewardCategory.discount => Icons.percent_rounded,
    RewardCategory.voucher => Icons.confirmation_number_rounded,
    RewardCategory.experience => Icons.auto_awesome_rounded,
  };
}

LinearGradient _categoryGradient(RewardCategory category) {
  return switch (category) {
    RewardCategory.gift => const LinearGradient(
      colors: <Color>[AppColors.primaryContainer, AppColors.primary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    RewardCategory.discount => const LinearGradient(
      colors: <Color>[AppColors.secondaryContainer, AppColors.secondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    RewardCategory.voucher => const LinearGradient(
      colors: <Color>[AppColors.primaryContainer, AppColors.secondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    RewardCategory.experience => const LinearGradient(
      colors: <Color>[AppColors.background, AppColors.primaryContainer],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  };
}
