import 'package:flutter/material.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';

import '../models/activity_item.dart';

class ActivityFeed extends StatelessWidget {
  const ActivityFeed({
    super.key,
    required this.activities,
    required this.onEarnPressed,
  });

  final List<ActivityItem> activities;
  final VoidCallback onEarnPressed;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _EmptyActivityState(onEarnPressed: onEarnPressed),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final activity = activities[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ActivityTile(activity: activity),
          );
        }, childCount: activities.length),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final ActivityItem activity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (activity.kind) {
      ActivityKind.earn => Icons.add_circle_rounded,
      ActivityKind.spend => Icons.remove_circle_rounded,
      ActivityKind.bonus => Icons.auto_awesome_rounded,
      ActivityKind.campaign => Icons.campaign_rounded,
      ActivityKind.tier => Icons.workspace_premium_rounded,
    };
    final tone = activity.isPositive ? AppColors.secondary : AppColors.error;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: tone.withValues(alpha: 0.2),
          child: Icon(icon, size: 22, color: tone),
        ),
        title: Text(
          activity.title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            activity.subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onBackground,
            ),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              activity.signedPointsLabel,
              style: theme.textTheme.titleSmall?.copyWith(
                color: tone,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _timeLabel(activity.createdAt),
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeLabel(DateTime createdAt) {
    final delta = DateTime.now().difference(createdAt);
    if (delta.inMinutes < 1) {
      return 'Now';
    }
    if (delta.inHours < 1) {
      return '${delta.inMinutes}m';
    }
    if (delta.inDays < 1) {
      return '${delta.inHours}h';
    }
    return '${delta.inDays}d';
  }
}

class _EmptyActivityState extends StatelessWidget {
  const _EmptyActivityState({required this.onEarnPressed});

  final VoidCallback onEarnPressed;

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
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history_rounded, size: 48, color: AppColors.outline),
          const SizedBox(height: 16),
          Text(
            'No activity yet',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan a merchant QR to earn your first points.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onEarnPressed,
            child: const Text('Earn points now'),
          ),
        ],
      ),
    );
  }
}
