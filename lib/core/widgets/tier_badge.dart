import 'package:flutter/material.dart';

import '../models/points_account.dart';
import '../theme/app_colors.dart';

class TierBadge extends StatelessWidget {
  const TierBadge({
    super.key,
    required this.tier,
    required this.label,
    this.compact = false,
  });

  final LoyaltyTier tier;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(tier);
    final padding = compact
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
        : const EdgeInsets.symmetric(horizontal: 14, vertical: 10);

    return Semantics(
      label: 'Tier ${label.toLowerCase()}',
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: palette.foreground, width: 1),
          boxShadow: tier == LoyaltyTier.platinum
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.18),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              size: compact ? 16 : 18,
              color: palette.foreground,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: palette.foreground,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _TierPalette _paletteFor(LoyaltyTier tier) {
    return switch (tier) {
      LoyaltyTier.bronze => const _TierPalette(
        background: AppColors.primaryContainer,
        foreground: AppColors.secondary,
      ),
      LoyaltyTier.silver => const _TierPalette(
        background: AppColors.surface,
        foreground: AppColors.onBackground,
      ),
      LoyaltyTier.gold => const _TierPalette(
        background: AppColors.secondaryContainer,
        foreground: AppColors.secondary,
      ),
      LoyaltyTier.platinum => const _TierPalette(
        background: AppColors.background,
        foreground: AppColors.primary,
      ),
    };
  }
}

class _TierPalette {
  const _TierPalette({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
