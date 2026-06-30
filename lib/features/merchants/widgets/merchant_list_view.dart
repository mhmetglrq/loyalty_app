import 'package:flutter/material.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/empty_state.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';

class MerchantListView extends StatelessWidget {
  const MerchantListView({
    super.key,
    required this.merchants,
    required this.selectedMerchantId,
    required this.onMerchantTap,
    required this.onClearFilters,
    this.onMerchantDetailTap,
    this.emptySubtitle =
        'Try a different search or clear the current city filter.',
  });

  final List<Merchant> merchants;
  final String? selectedMerchantId;
  final ValueChanged<Merchant> onMerchantTap;
  final VoidCallback onClearFilters;
  final ValueChanged<Merchant>? onMerchantDetailTap;
  final String emptySubtitle;

  @override
  Widget build(BuildContext context) {
    if (merchants.isEmpty) {
      return EmptyState(
        icon: Icons.storefront_rounded,
        title: 'No merchants found',
        subtitle: emptySubtitle,
        cta: FilledButton(
          onPressed: onClearFilters,
          child: const Text('Clear filters'),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: merchants.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final merchant = merchants[index];
        final selected = merchant.id == selectedMerchantId;
        return _MerchantTile(
          merchant: merchant,
          selected: selected,
          onTap: () => onMerchantTap(merchant),
          onDetailsTap: onMerchantDetailTap == null
              ? null
              : () => onMerchantDetailTap!(merchant),
        );
      },
    );
  }
}

class _MerchantTile extends StatelessWidget {
  const _MerchantTile({
    required this.merchant,
    required this.selected,
    required this.onTap,
    required this.onDetailsTap,
  });

  final Merchant merchant;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDetailsTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final borderColor = selected ? AppColors.secondary : AppColors.outline;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: borderColor, width: 1),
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
                tag: merchant.heroTag,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.secondaryContainer
                        : AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    merchant.initials,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: selected
                          ? AppColors.secondary
                          : AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            merchant.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _PointsChip(label: merchant.earnRateLabel),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      merchant.locationLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      merchant.openingHours,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (merchant.hasPhoneNumber) ...[
                      const SizedBox(height: 8),
                      Text(
                        merchant.phoneNumber!,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selected ? 'Selected merchant' : 'Tap to preview',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: selected
                                  ? AppColors.secondary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (onDetailsTap != null)
                          TextButton(
                            onPressed: onDetailsTap,
                            child: const Text('Details'),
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
}

class _PointsChip extends StatelessWidget {
  const _PointsChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.secondary, width: 1),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.secondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
