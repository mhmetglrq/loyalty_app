import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/models/points_account.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/skeleton_loader.dart';
import 'package:loyalty_app/core/widgets/tier_badge.dart';

import '../domain/tier_model.dart';
import 'tier_notifier.dart';

class TierScreen extends ConsumerWidget {
  const TierScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tierAsync = ref.watch(tierNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
        title: const Text('Tier progress'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              unawaited(ref.read(tierNotifierProvider.notifier).load());
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: tierAsync.when(
          loading: () => const _TierLoadingView(),
          error: (error, stackTrace) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ErrorBanner(
                    title: 'Tier progress unavailable',
                    message: error.toString(),
                    actionLabel: 'Retry',
                    onAction: () {
                      unawaited(ref.read(tierNotifierProvider.notifier).load());
                    },
                  ),
                ),
              ),
            );
          },
          data: (tierModel) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CurrentTierCard(tierModel: tierModel),
                        const SizedBox(height: 20),
                        _JourneyCard(tierModel: tierModel),
                        const SizedBox(height: 20),
                        _BenefitsTable(tierModel: tierModel),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CurrentTierCard extends StatelessWidget {
  const _CurrentTierCard({required this.tierModel});

  final TierModel tierModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current tier',
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 16),
          TierBadge(
            tier: tierModel.currentTier,
            label: _tierLabel(tierModel.currentTier),
          ),
          const SizedBox(height: 16),
          Text(
            '${tierModel.pointsToNextTier} points to next tier',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: tierModel.progress),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(9999),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: AppColors.primaryContainer,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.tierModel});

  final TierModel tierModel;

  @override
  Widget build(BuildContext context) {
    final tiers = LoyaltyTier.values;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tier journey',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List<Widget>.generate(tiers.length, (index) {
              final tier = tiers[index];
              final isCurrent = tier == tierModel.currentTier;
              final reached =
                  tiers.indexOf(tier) <= tiers.indexOf(tierModel.currentTier);
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: reached
                            ? AppColors.secondaryContainer
                            : AppColors.primaryContainer,
                        border: Border.all(
                          color: isCurrent
                              ? AppColors.secondary
                              : AppColors.outline,
                          width: isCurrent ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: reached
                                    ? AppColors.secondary
                                    : AppColors.onBackground,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _tierLabel(tier),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isCurrent
                            ? AppColors.secondary
                            : AppColors.onBackground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _BenefitsTable extends StatelessWidget {
  const _BenefitsTable({required this.tierModel});

  final TierModel tierModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <MapEntry<String, String>>[
      MapEntry('Current balance', tierModel.balance.toString()),
      MapEntry('Next tier', _tierLabel(tierModel.nextTier)),
      MapEntry('Updated', tierModel.updatedAt.toLocal().toString()),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Benefits comparison',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final row in rows) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    row.key,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    row.value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _TierLoadingView extends StatelessWidget {
  const _TierLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        SkeletonCard(height: 180, borderRadius: 16),
        SizedBox(height: 16),
        SkeletonCard(height: 220, borderRadius: 16),
        SizedBox(height: 16),
        SkeletonCard(height: 180, borderRadius: 16),
      ],
    );
  }
}

String _tierLabel(LoyaltyTier tier) {
  return switch (tier) {
    LoyaltyTier.bronze => 'Bronze',
    LoyaltyTier.silver => 'Silver',
    LoyaltyTier.gold => 'Gold',
    LoyaltyTier.platinum => 'Platinum',
  };
}
