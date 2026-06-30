import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/models/points_account.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/points_balance_chip.dart';
import 'package:loyalty_app/core/widgets/skeleton_loader.dart';
import 'package:loyalty_app/core/widgets/tier_badge.dart';
import 'package:loyalty_app/features/earn/screens/earn_screen.dart';
import 'package:loyalty_app/features/rewards/screens/rewards_catalog_screen.dart';
import 'package:loyalty_app/features/tier/presentation/tier_screen.dart';

import '../providers/home_notifier.dart';
import '../repositories/home_repository.dart';
import '../widgets/activity_feed.dart';
import '../widgets/campaigns_carousel.dart';

const double _screenPadding = 20.0;
const double _contentMaxWidth = 840.0;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _campaignController = PageController(
    viewportFraction: 0.92,
  );

  @override
  void dispose() {
    _campaignController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(homeNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: dashboardAsync.when(
          loading: _buildLoading,
          error: (error, stackTrace) {
            return _HomeErrorView(
              message: _failureMessage(error),
              onRetry: () {
                unawaited(ref.read(homeNotifierProvider.notifier).refresh());
              },
            );
          },
          data: (dashboard) {
            final selectedIndex = ref.watch(homeCarouselIndexProvider);
            final clampedIndex = dashboard.campaigns.isEmpty
                ? 0
                : math.min(selectedIndex, dashboard.campaigns.length - 1);

            return LayoutBuilder(
              builder: (context, constraints) {
                return CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.onBackground,
                      elevation: 0,
                      pinned: true,
                      titleSpacing: _screenPadding,
                      title: Text(
                        'LoyaltyPlus',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      actions: [
                        IconButton(
                          tooltip: 'Refresh',
                          onPressed: () {
                            unawaited(
                              ref.read(homeNotifierProvider.notifier).refresh(),
                            );
                          },
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              _screenPadding,
                              8,
                              _screenPadding,
                              0,
                            ),
                            child: _BalanceHeroCard(
                              dashboard: dashboard,
                              onQuickEarnPressed: _openEarn,
                              onViewRewardsPressed: _openRewards,
                              onViewTierPressed: _openTier,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: _screenPadding,
                            ),
                            child: _SectionHeader(
                              title: 'Active campaigns',
                              actionLabel: 'View all',
                              onActionPressed: _openRewards,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: _screenPadding,
                            ),
                            child: CampaignsCarousel(
                              campaigns: dashboard.campaigns,
                              controller: _campaignController,
                              selectedIndex: clampedIndex,
                              onPageChanged: (index) {
                                ref
                                    .read(homeCarouselIndexProvider.notifier)
                                    .select(index);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: _screenPadding,
                            ),
                            child: _SectionHeader(
                              title: 'Recent activity',
                              actionLabel: 'History',
                              onActionPressed: _openRewards,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    ActivityFeed(
                      activities: dashboard.activities,
                      onEarnPressed: _openEarn,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.onBackground,
          elevation: 0,
          pinned: true,
          titleSpacing: _screenPadding,
          title: Text(
            'LoyaltyPlus',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: _screenPadding),
                child: SkeletonCard(height: 190, borderRadius: 16),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: _screenPadding),
                child: SkeletonCard(height: 230, borderRadius: 16),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: _screenPadding),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: SkeletonCard(height: 72, borderRadius: 16),
              ),
              childCount: 4,
            ),
          ),
        ),
      ],
    );
  }

  String _failureMessage(Object error) => error.toString();

  void _openEarn() {
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const EarnScreen()));
  }

  void _openRewards() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RewardsCatalogScreen()),
    );
  }

  void _openTier() {
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const TierScreen()));
  }
}

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.dashboard,
    required this.onQuickEarnPressed,
    required this.onViewRewardsPressed,
    required this.onViewTierPressed,
  });

  final HomeDashboard dashboard;
  final VoidCallback onQuickEarnPressed;
  final VoidCallback onViewRewardsPressed;
  final VoidCallback onViewTierPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = dashboard.pointsAccount;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dashboard.memberName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total points balance',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onBackground,
                      ),
                    ),
                  ],
                ),
              ),
              TierBadge(tier: points.tier, label: _tierLabel(points.tier)),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: points.balance.toDouble()),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                value.round().toString(),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            '${points.pointsToNextTier} points to the next tier',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              PointsBalanceChip(points: points.balance, label: 'points'),
              OutlinedButton(
                onPressed: onViewTierPressed,
                child: const Text('Tier progress'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onQuickEarnPressed,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('Quick earn'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewRewardsPressed,
                  child: const Text('Rewards'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _tierLabel(LoyaltyTier tier) {
    return switch (tier) {
      LoyaltyTier.bronze => 'Bronze',
      LoyaltyTier.silver => 'Silver',
      LoyaltyTier.gold => 'Gold',
      LoyaltyTier.platinum => 'Platinum',
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onActionPressed,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(onPressed: onActionPressed, child: Text(actionLabel)),
      ],
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.onBackground,
          elevation: 0,
          pinned: true,
          titleSpacing: _screenPadding,
          title: Text(
            'LoyaltyPlus',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _screenPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ErrorBanner(
                  title: 'Home dashboard unavailable',
                  message: message,
                  actionLabel: 'Retry',
                  onAction: onRetry,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
