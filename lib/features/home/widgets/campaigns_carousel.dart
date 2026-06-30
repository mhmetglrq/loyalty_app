import 'package:flutter/material.dart';

import 'package:loyalty_app/core/models/campaign.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';

class CampaignsCarousel extends StatelessWidget {
  const CampaignsCarousel({
    super.key,
    required this.campaigns,
    required this.controller,
    required this.selectedIndex,
    required this.onPageChanged,
  });

  final List<Campaign> campaigns;
  final PageController controller;
  final int selectedIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) {
      return const _EmptyCampaignsState();
    }

    return Column(
      children: [
        SizedBox(
          height: 216,
          child: PageView.builder(
            controller: controller,
            itemCount: campaigns.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final campaign = campaigns[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _CampaignCard(campaign: campaign),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(campaigns.length, (index) {
            final selected = index == selectedIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: selected ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: selected ? AppColors.secondary : AppColors.outline,
                borderRadius: BorderRadius.circular(9999),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countdown = campaign.isExpired
        ? 'Expired'
        : '${campaign.pointsRemaining} points to unlock ${campaign.rewardDescription ?? 'the reward'}';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.primaryContainer],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    campaign.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (campaign.flashOffer) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.secondary, width: 1),
                    ),
                    child: Text(
                      'Flash',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              campaign.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onBackground,
              ),
            ),
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: campaign.progress),
              duration: const Duration(milliseconds: 700),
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
            const SizedBox(height: 12),
            Text(
              countdown,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCampaignsState extends StatelessWidget {
  const _EmptyCampaignsState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      height: 216,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_activity_outlined,
              size: 48,
              color: AppColors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No active campaigns',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for limited-time offers.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
