import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/empty_state.dart';
import 'package:loyalty_app/core/widgets/shimmer_loader.dart';

import '../models/campaign.dart';
import '../models/user_campaign_progress.dart';
import '../providers/campaigns_notifier.dart';

class CampaignDetailScreen extends ConsumerStatefulWidget {
  const CampaignDetailScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<CampaignDetailScreen> createState() =>
      _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends ConsumerState<CampaignDetailScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(campaignsNotifierProvider);
    final selectedFilter = ref.watch(campaignsFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
        title: Text(
          'Campaign details',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: _buildLoading,
          error: (error, stackTrace) {
            return _buildError(error.toString());
          },
          data: (state) {
            final campaign = state.campaignById(widget.campaignId);
            if (campaign == null) {
              return _buildMissing();
            }

            final progress = state.progressFor(widget.campaignId);
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroBanner(campaign: campaign, now: _now),
                        const SizedBox(height: 16),
                        _DetailCard(
                          campaign: campaign,
                          progress: progress,
                          onRetry: () => ref
                              .read(campaignsNotifierProvider.notifier)
                              .refresh(),
                          activeFilter: selectedFilter,
                          now: _now,
                        ),
                        const SizedBox(height: 16),
                        _ProgressTimeline(
                          campaign: campaign,
                          progress: progress,
                        ),
                        const SizedBox(height: 16),
                        _BenefitsTable(campaign: campaign),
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

  Widget _buildLoading() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: const <Widget>[
        ShimmerCard(height: 220, borderRadius: 16),
        SizedBox(height: 16),
        ShimmerCard(height: 220, borderRadius: 16),
        SizedBox(height: 16),
        ShimmerCard(height: 180, borderRadius: 16),
      ],
    );
  }

  Widget _buildMissing() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        EmptyState(
          icon: Icons.local_fire_department_outlined,
          title: 'Campaign not found',
          subtitle: 'The selected campaign is no longer available.',
          cta: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Go back'),
          ),
        ),
      ],
    );
  }

  Widget _buildError(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Unable to load campaign',
          subtitle: message,
          cta: FilledButton(
            onPressed: () =>
                ref.read(campaignsNotifierProvider.notifier).refresh(),
            child: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.campaign, required this.now});

  final Campaign campaign;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final countdown = _countdownLabel(campaign.endsAt.difference(now));

    return Hero(
      tag: campaign.heroTag,
      child: Container(
        width: double.infinity,
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline, width: 1),
          gradient: LinearGradient(
            colors: _gradientFor(campaign),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (campaign.flashOffer) const _Pill(label: 'Flash offer'),
              const SizedBox(height: 12),
              Text(
                campaign.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                campaign.partnerName ?? 'Partner campaign',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onPrimary.withAlpha(220),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Pill(label: campaign.isExpired ? 'Ended' : countdown),
                  const SizedBox(width: 8),
                  _Pill(
                    label: campaign.pointsRemaining == 0
                        ? 'Unlocked'
                        : '${campaign.pointsRemaining} points left',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _gradientFor(Campaign campaign) {
    if (campaign.flashOffer) {
      return const <Color>[
        AppColors.primary,
        AppColors.secondary,
        AppColors.primary,
      ];
    }
    if (campaign.isEndingSoon) {
      return const <Color>[
        AppColors.primaryContainer,
        AppColors.primary,
        AppColors.secondaryContainer,
      ];
    }
    return const <Color>[
      AppColors.surface,
      AppColors.primaryContainer,
      AppColors.surface,
    ];
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.campaign,
    required this.progress,
    required this.onRetry,
    required this.activeFilter,
    required this.now,
  });

  final Campaign campaign;
  final UserCampaignProgress? progress;
  final VoidCallback onRetry;
  final CampaignsFilter activeFilter;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final progressValue = progress?.progress ?? campaign.progress;
    final progressLabel = progress?.statusLabel ?? campaign.progressLabel;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress overview',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      campaign.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onBackground.withAlpha(184),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(onPressed: onRetry, child: const Text('Refresh')),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progressValue),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(9999),
                child: LinearProgressIndicator(
                  minHeight: 10,
                  value: value,
                  backgroundColor: AppColors.primaryContainer,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                progressLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onBackground.withAlpha(153),
                ),
              ),
              Text(
                campaign.isExpired
                    ? 'Expired'
                    : _countdownLabel(campaign.endsAt.difference(now)),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: campaign.isEndingSoon
                      ? AppColors.error
                      : AppColors.onBackground.withAlpha(153),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatChip(label: 'Current filter: ${activeFilter.label}'),
              _StatChip(label: 'Goal ${campaign.pointsGoal}'),
              _StatChip(label: 'Earn ${campaign.pointsRemaining} more'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressTimeline extends StatelessWidget {
  const _ProgressTimeline({required this.campaign, required this.progress});

  final Campaign campaign;
  final UserCampaignProgress? progress;

  @override
  Widget build(BuildContext context) {
    final value = progress?.progress ?? campaign.progress;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Timeline', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: _TimelineNode(
                  label: 'Start',
                  active: true,
                  filled: true,
                ),
              ),
              Expanded(
                child: _TimelineNode(
                  label: 'Progress',
                  active: value > 0.33,
                  filled: value > 0.33,
                ),
              ),
              Expanded(
                child: _TimelineNode(
                  label: 'Almost there',
                  active: value > 0.66,
                  filled: value > 0.66,
                ),
              ),
              Expanded(
                child: _TimelineNode(
                  label: 'Unlocked',
                  active: value >= 1.0,
                  filled: value >= 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BenefitsTable extends StatelessWidget {
  const _BenefitsTable({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Benefits', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _BenefitRow(label: 'Campaign', value: campaign.title),
          _BenefitRow(
            label: 'Partner',
            value: campaign.partnerName ?? 'Partner',
          ),
          _BenefitRow(
            label: 'Reward',
            value: campaign.rewardDescription ?? 'Special reward',
          ),
          _BenefitRow(
            label: 'Status',
            value: campaign.isExpired
                ? 'Ended'
                : campaign.isEndingSoon
                ? 'Ending soon'
                : 'Live',
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onBackground.withAlpha(153),
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({
    required this.label,
    required this.active,
    required this.filled,
  });

  final String label;
  final bool active;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: filled ? AppColors.secondary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppColors.secondary : AppColors.outline,
              width: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: active
                ? AppColors.onBackground
                : AppColors.onBackground.withAlpha(153),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.secondary, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.onSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

String _countdownLabel(Duration remaining) {
  if (remaining.isNegative) {
    return 'Ended';
  }
  if (remaining.inDays > 0) {
    return '${remaining.inDays}d left';
  }
  if (remaining.inHours > 0) {
    return '${remaining.inHours}h left';
  }
  if (remaining.inMinutes > 0) {
    return '${remaining.inMinutes}m left';
  }
  return 'Ending soon';
}
