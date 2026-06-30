import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';
import 'package:loyalty_app/features/merchants/widgets/merchant_map_view.dart';

class MerchantDetailScreen extends StatelessWidget {
  const MerchantDetailScreen({super.key, required this.merchant});

  final Merchant merchant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          merchant.name,
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.secondary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Hero(
                    tag: merchant.heroTag,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.outline, width: 1),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(painter: _MerchantHaloPainter()),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryContainer,
                                    borderRadius: BorderRadius.circular(9999),
                                    border: Border.all(
                                      color: AppColors.secondary,
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    merchant.initials,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          color: AppColors.secondary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  merchant.locationLabel,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ],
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
                            merchant.name,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            merchant.address,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _DetailRow(
                            icon: Icons.schedule_rounded,
                            label: 'Hours',
                            value: merchant.openingHours,
                          ),
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: Icons.stars_rounded,
                            label: 'Earn rate',
                            value: merchant.earnRateLabel,
                          ),
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: Icons.location_on_rounded,
                            label: 'City',
                            value: merchant.city,
                          ),
                          if (merchant.hasPhoneNumber) ...[
                            const SizedBox(height: 12),
                            _DetailRow(
                              icon: Icons.call_rounded,
                              label: 'Phone',
                              value: merchant.phoneNumber!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Location',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 280,
                      child: MerchantMapView(
                        merchants: <Merchant>[merchant],
                        selectedMerchantId: merchant.id,
                        onMerchantTap: (_) {},
                        onMerchantDetailTap: null,
                        onClearFilters: () {},
                        showSelectedMerchantCard: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: merchant.hasPhoneNumber
                              ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(merchant.phoneNumber!),
                                    ),
                                  );
                                }
                              : null,
                          child: const Text('Call merchant'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ),
                    ],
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MerchantHaloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.max(size.width, size.height);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          AppColors.secondary.withValues(alpha: 0.24),
          AppColors.primary.withValues(alpha: 0.12),
          AppColors.primaryContainer.withValues(alpha: 0),
        ],
        stops: const <double>[0, 0.6, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
