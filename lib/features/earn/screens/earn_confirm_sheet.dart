import 'package:flutter/material.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';

import '../models/earn_result.dart';

class EarnConfirmSheet extends StatelessWidget {
  const EarnConfirmSheet({
    super.key,
    required this.merchant,
    required this.balanceBefore,
    required this.onConfirm,
  });

  final EarnMerchant merchant;
  final int balanceBefore;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balanceAfter = balanceBefore + merchant.pointsPreview;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Confirm earn',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _SummaryTile(
              label: 'Merchant',
              value: merchant.name,
              subtitle: merchant.displayCode,
            ),
            const SizedBox(height: 8),
            _SummaryTile(
              label: 'Points',
              value: '+${merchant.pointsPreview}',
              subtitle: merchant.earnRate,
            ),
            const SizedBox(height: 8),
            _SummaryTile(
              label: 'Balance after',
              value: balanceAfter.toString(),
              subtitle: '$balanceBefore -> $balanceAfter',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onConfirm,
                child: const Text('Confirm earn'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
