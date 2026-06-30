import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';

import '../models/redeemed_reward.dart';
import '../models/reward.dart';
import '../providers/rewards_notifier.dart';
import 'reward_qr_screen.dart';

class RewardDetailScreen extends ConsumerWidget {
  const RewardDetailScreen({super.key, required this.reward});

  final Reward reward;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(rewardsNotifierProvider);
    final catalogState = catalogAsync.valueOrNull;
    final balance = catalogState?.balance ?? 0;
    final canRedeem =
        catalogState?.canRedeem(reward) ?? balance >= reward.pointsCost;
    final redeeming = catalogState?.redeemingRewardId == reward.id;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          reward.title,
          style: textTheme.titleLarge?.copyWith(color: AppColors.secondary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Hero(
                    tag: 'reward-thumb-${reward.id}',
                    child: Container(
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.outline, width: 1),
                        gradient: _categoryGradient(reward.category),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _RewardDetailGlowPainter(
                                category: reward.category,
                              ),
                            ),
                          ),
                          Center(
                            child: Icon(
                              _categoryIcon(reward.category),
                              size: 88,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(
                        color: AppColors.outline,
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            reward.title,
                            style: textTheme.headlineMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            reward.description,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _StatChip(
                                label: '${reward.pointsCost} pts',
                                icon: Icons.stars_rounded,
                              ),
                              _StatChip(
                                label: _categoryLabel(reward.category),
                                icon: _categoryIcon(reward.category),
                              ),
                              _StatChip(
                                label: reward.partnerName ?? 'Partner reward',
                                icon: Icons.storefront_rounded,
                              ),
                              _StatChip(
                                label: reward.stock == null
                                    ? 'Unlimited'
                                    : '${reward.stock} left',
                                icon: Icons.inventory_2_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            canRedeem
                                ? 'This reward can be redeemed now.'
                                : balance < reward.pointsCost
                                ? 'You need ${reward.pointsCost - balance} more points.'
                                : 'This reward is currently unavailable.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: canRedeem
                                  ? AppColors.secondary
                                  : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Tooltip(
                    message: canRedeem
                        ? 'Redeem reward'
                        : 'You do not have enough points',
                    child: FilledButton(
                      onPressed: redeeming || !canRedeem
                          ? null
                          : () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  backgroundColor: AppColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: const BorderSide(
                                      color: AppColors.outline,
                                      width: 1,
                                    ),
                                  ),
                                  title: const Text('Redeem reward?'),
                                  content: Text(
                                    'Use ${reward.pointsCost} points to claim ${reward.title}.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(
                                        dialogContext,
                                      ).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(dialogContext).pop(true),
                                      child: const Text('Redeem'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirmed != true) {
                                return;
                              }

                              final notifier = ref.read(
                                rewardsNotifierProvider.notifier,
                              );
                              final result = await notifier.redeemReward(
                                reward,
                              );
                              if (!context.mounted) {
                                return;
                              }

                              if (result is Ok<RedeemedReward>) {
                                final redeemed = result.value;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Reward redeemed successfully.',
                                    ),
                                  ),
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        RewardQrScreen(reward: redeemed),
                                  ),
                                );
                              } else {
                                final failure = result.failure;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(failure.message)),
                                );
                              }
                            },
                      child: redeeming
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Redeem now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardDetailGlowPainter extends CustomPainter {
  const _RewardDetailGlowPainter({required this.category});

  final RewardCategory category;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.42;
    final colors = _categoryGradient(category).colors;
    paint.shader = RadialGradient(
      colors: <Color>[
        colors.last.withValues(alpha: 0.28),
        AppColors.background.withValues(alpha: 0),
      ],
      stops: const <double>[0.0, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RewardDetailGlowPainter oldDelegate) {
    return oldDelegate.category != category;
  }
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

IconData _categoryIcon(RewardCategory category) {
  return switch (category) {
    RewardCategory.gift => Icons.card_giftcard_rounded,
    RewardCategory.discount => Icons.percent_rounded,
    RewardCategory.voucher => Icons.confirmation_number_rounded,
    RewardCategory.experience => Icons.auto_awesome_rounded,
  };
}

String _categoryLabel(RewardCategory category) {
  return switch (category) {
    RewardCategory.gift => 'Gift',
    RewardCategory.discount => 'Discount',
    RewardCategory.voucher => 'Voucher',
    RewardCategory.experience => 'Experience',
  };
}
