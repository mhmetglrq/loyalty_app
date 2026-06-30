import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/shimmer_loader.dart';

import '../models/redeemed_reward.dart';
import '../providers/my_rewards_notifier.dart';
import 'reward_qr_screen.dart';
import 'rewards_catalog_screen.dart';

class MyRewardsScreen extends ConsumerWidget {
  const MyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewardsAsync = ref.watch(myRewardsNotifierProvider);
    final selectedTab = ref.watch(myRewardsFilterProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          'My Rewards',
          style: textTheme.titleLarge?.copyWith(color: AppColors.secondary),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () =>
                ref.read(myRewardsNotifierProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: DefaultTabController(
          length: 3,
          child: rewardsAsync.when(
            loading: () => const _MyRewardsLoading(),
            error: (error, stackTrace) {
              return _MyRewardsError(
                message: error.toString(),
                onRetry: () =>
                    ref.read(myRewardsNotifierProvider.notifier).refresh(),
              );
            },
            data: (rewards) {
              final filtered = rewards
                  .where((reward) => reward.status == selectedTab)
                  .toList(growable: false);

              return Column(
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TabBar(
                      indicatorColor: AppColors.secondary,
                      labelColor: AppColors.onSurface,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      tabs: const [
                        Tab(text: 'Active'),
                        Tab(text: 'Used'),
                        Tab(text: 'Expired'),
                      ],
                      onTap: (index) {
                        ref
                            .read(myRewardsFilterProvider.notifier)
                            .select(RedeemedRewardStatus.values[index]);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: filtered.isEmpty
                        ? _MyRewardsEmptyState(
                            onBrowseRewards: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const RewardsCatalogScreen(),
                                ),
                              );
                            },
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (context, separatorIndex) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final redeemedReward = filtered[index];
                              return _RedeemedRewardCard(
                                reward: redeemedReward,
                                onTap:
                                    redeemedReward.status ==
                                        RedeemedRewardStatus.active
                                    ? () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => RewardQrScreen(
                                              reward: redeemedReward,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RedeemedRewardCard extends StatelessWidget {
  const _RedeemedRewardCard({required this.reward, required this.onTap});

  final RedeemedReward reward;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = _statusColor(reward.status);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'redeemed-${reward.id}',
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.secondary),
                  ),
                  child: Icon(
                    reward.status == RedeemedRewardStatus.active
                        ? Icons.qr_code_2_rounded
                        : Icons.workspace_premium_rounded,
                    color: AppColors.secondary,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reward.title,
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        _StatusPill(status: reward.status, color: statusColor),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reward.partnerName ?? 'Partner reward',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Code: ${reward.redemptionCode}',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<int>(
                      stream: _ticker(),
                      builder: (context, snapshot) {
                        final label =
                            reward.status == RedeemedRewardStatus.active
                            ? _countdownLabel(reward.expiresAt)
                            : 'Redeemed ${_relativeLabel(reward.redeemedAt)}';
                        return Text(
                          label,
                          style: textTheme.bodySmall?.copyWith(
                            color:
                                reward.status == RedeemedRewardStatus.active &&
                                    reward.expiresAt
                                            .difference(DateTime.now())
                                            .inHours <=
                                        24
                                ? AppColors.error
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                          ),
                        );
                      },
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
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.color});

  final RedeemedRewardStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: color),
      ),
      child: Text(
        status.name,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}

class _MyRewardsEmptyState extends StatelessWidget {
  const _MyRewardsEmptyState({required this.onBrowseRewards});

  final VoidCallback onBrowseRewards;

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
              Icons.card_giftcard_outlined,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No redeemed rewards yet',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Claim a reward from the catalog and it will appear here.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onBrowseRewards,
              child: const Text('Browse rewards'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyRewardsLoading extends StatelessWidget {
  const _MyRewardsLoading();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 4,
      separatorBuilder: (context, separatorIndex) => const SizedBox(height: 12),
      itemBuilder: (context, index) => const _RedeemedRewardSkeleton(),
    );
  }
}

class _RedeemedRewardSkeleton extends StatelessWidget {
  const _RedeemedRewardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        height: 116,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
      ),
    );
  }
}

class _MyRewardsError extends StatelessWidget {
  const _MyRewardsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load rewards',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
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

Stream<int> _ticker() =>
    Stream<int>.periodic(const Duration(seconds: 1), (value) => value);

String _countdownLabel(DateTime expiresAt) {
  final remaining = expiresAt.difference(DateTime.now());
  if (remaining.isNegative) {
    return 'Expired';
  }

  final days = remaining.inDays;
  final hours = remaining.inHours.remainder(24);
  final minutes = remaining.inMinutes.remainder(60);

  if (days > 0) {
    return 'Expires in ${days}d ${hours}h';
  }
  if (hours > 0) {
    return 'Expires in ${hours}h ${minutes}m';
  }
  return 'Expires in ${minutes}m';
}

String _relativeLabel(DateTime timestamp) {
  final elapsed = DateTime.now().difference(timestamp);
  if (elapsed.inDays > 0) {
    return '${elapsed.inDays}d ago';
  }
  if (elapsed.inHours > 0) {
    return '${elapsed.inHours}h ago';
  }
  if (elapsed.inMinutes > 0) {
    return '${elapsed.inMinutes}m ago';
  }
  return 'just now';
}

Color _statusColor(RedeemedRewardStatus status) {
  return switch (status) {
    RedeemedRewardStatus.active => AppColors.secondary,
    RedeemedRewardStatus.used => AppColors.primary,
    RedeemedRewardStatus.expired => AppColors.error,
  };
}
