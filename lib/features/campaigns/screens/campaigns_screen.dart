import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/empty_state.dart';
import 'package:loyalty_app/core/widgets/shimmer_loader.dart';

import '../models/campaign.dart';
import '../models/user_campaign_progress.dart';
import '../providers/campaigns_notifier.dart';
import 'campaign_detail_screen.dart';

class CampaignsScreen extends ConsumerStatefulWidget {
  const CampaignsScreen({super.key});

  @override
  ConsumerState<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends ConsumerState<CampaignsScreen> {
  static const double _screenPadding = 20;
  static const double _contentMaxWidth = 840;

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
          'Campaigns & Offers',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Refresh',
            onPressed: () =>
                ref.read(campaignsNotifierProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: _buildLoading,
          error: (error, stackTrace) {
            return _buildError(
              message: error is StateError ? error.message : error.toString(),
            );
          },
          data: (state) {
            final campaigns = state.campaigns
                .where(selectedFilter.matches)
                .toList(growable: false);
            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(campaignsNotifierProvider.notifier).refresh(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  if (state.hasError)
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _contentMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              _screenPadding,
                              0,
                              _screenPadding,
                              16,
                            ),
                            child: _ErrorStrip(message: state.errorMessage!),
                          ),
                        ),
                      ),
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
                          child: _Header(
                            state: state,
                            onQuickRefresh: () => ref
                                .read(campaignsNotifierProvider.notifier)
                                .refresh(),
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
                          child: _FilterBar(
                            filter: selectedFilter,
                            onSelected: (filter) {
                              ref
                                  .read(campaignsFilterProvider.notifier)
                                  .select(filter);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  if (state.flashOffers().isNotEmpty)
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
                            child: _Section(
                              title: 'Flash offers',
                              subtitle:
                                  'Limited-time rewards that expire fast.',
                              child: SizedBox(
                                height: 222,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: state.flashOffers().length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    final campaign = state.flashOffers()[index];
                                    return SizedBox(
                                      width: 290,
                                      child: _CampaignCard(
                                        campaign: campaign,
                                        progress: state.progressFor(
                                          campaign.id,
                                        ),
                                        onTap: () =>
                                            _openDetail(context, campaign),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (state.flashOffers().isNotEmpty)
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
                          child: _Section(
                            title: 'Current campaigns',
                            subtitle: 'Earn progress bars and unlock rewards.',
                            child: campaigns.isEmpty
                                ? _EmptyCampaignsState(
                                    onClearFilters: () {
                                      ref
                                          .read(
                                            campaignsFilterProvider.notifier,
                                          )
                                          .clear();
                                    },
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: campaigns.length,
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final campaign = campaigns[index];
                                      return _CampaignCard(
                                        campaign: campaign,
                                        progress: state.progressFor(
                                          campaign.id,
                                        ),
                                        onTap: () =>
                                            _openDetail(context, campaign),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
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
      padding: const EdgeInsets.fromLTRB(_screenPadding, 8, _screenPadding, 24),
      children: const <Widget>[
        _LoadingHeader(),
        SizedBox(height: 16),
        _LoadingFilterBar(),
        SizedBox(height: 16),
        _LoadingSection(title: 'Flash offers'),
        SizedBox(height: 12),
        ShimmerCard(height: 220, borderRadius: 16),
        SizedBox(height: 16),
        _LoadingSection(title: 'Current campaigns'),
        SizedBox(height: 12),
        ShimmerCard(height: 148, borderRadius: 16),
        SizedBox(height: 12),
        ShimmerCard(height: 148, borderRadius: 16),
      ],
    );
  }

  Widget _buildError({required String message}) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        _screenPadding,
        16,
        _screenPadding,
        24,
      ),
      children: [
        EmptyState(
          icon: Icons.local_fire_department_outlined,
          title: 'Campaigns unavailable',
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

  void _openDetail(BuildContext context, Campaign campaign) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CampaignDetailScreen(campaignId: campaign.id),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.onQuickRefresh});

  final CampaignsState state;
  final VoidCallback onQuickRefresh;

  @override
  Widget build(BuildContext context) {
    final active = state.activeCampaigns().length;
    final completed = state.completedCampaigns().length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unlock more by spending more.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Track live progress, flash timers, and campaign rewards from one place.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onBackground.withAlpha(184),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _StatusChip(label: '$active active'),
                    _StatusChip(label: '$completed completed'),
                    if (state.isRefreshing)
                      const _StatusChip(label: 'Refreshing'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FilledButton(
                onPressed: onQuickRefresh,
                child: const Text('Refresh'),
              ),
              const SizedBox(height: 8),
              Text(
                'Updated ${_formatClock(state.loadedAt)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.onBackground.withAlpha(153),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filter, required this.onSelected});

  final CampaignsFilter filter;
  final ValueChanged<CampaignsFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: CampaignsFilter.values
            .map((item) {
              final selected = item == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: selected,
                  label: Text(item.label),
                  onSelected: (_) => onSelected(item),
                  selectedColor: AppColors.primaryContainer,
                  backgroundColor: AppColors.surface,
                  labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected
                        ? AppColors.onPrimary
                        : AppColors.onBackground,
                  ),
                  side: const BorderSide(color: AppColors.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onBackground.withAlpha(153),
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _CampaignCard extends StatefulWidget {
  const _CampaignCard({
    required this.campaign,
    required this.progress,
    required this.onTap,
  });

  final Campaign campaign;
  final UserCampaignProgress? progress;
  final VoidCallback onTap;

  @override
  State<_CampaignCard> createState() => _CampaignCardState();
}

class _CampaignCardState extends State<_CampaignCard> {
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
    final campaign = widget.campaign;
    final progress = widget.progress;
    final countdown = _countdownLabel(campaign.endsAt.difference(_now));
    final indicatorValue = progress?.progress ?? campaign.progress;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: campaign.heroTag,
                child: Container(
                  height: 92,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    gradient: LinearGradient(
                      colors: _gradientFor(campaign),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        campaign.partnerName ?? 'Partner campaign',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            campaign.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (campaign.flashOffer)
                          const _StatusChip(label: 'Flash'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      campaign.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onBackground.withAlpha(184),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: indicatorValue),
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(9999),
                          child: LinearProgressIndicator(
                            minHeight: 8,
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
                          progress?.statusLabel ?? campaign.progressLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.onBackground.withAlpha(153),
                              ),
                        ),
                        Text(
                          campaign.isExpired ? 'Ended' : countdown,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: campaign.isEndingSoon
                                    ? AppColors.error
                                    : AppColors.onBackground.withAlpha(153),
                              ),
                        ),
                      ],
                    ),
                    if (campaign.rewardDescription != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        campaign.rewardDescription!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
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
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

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

class _LoadingHeader extends StatelessWidget {
  const _LoadingHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [ShimmerCard(height: 146, borderRadius: 16)],
    );
  }
}

class _LoadingFilterBar extends StatelessWidget {
  const _LoadingFilterBar();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ShimmerCard(width: 72, height: 36, borderRadius: 9999),
          SizedBox(width: 8),
          ShimmerCard(width: 84, height: 36, borderRadius: 9999),
          SizedBox(width: 8),
          ShimmerCard(width: 104, height: 36, borderRadius: 9999),
        ],
      ),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }
}

class _EmptyCampaignsState extends StatelessWidget {
  const _EmptyCampaignsState({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.local_fire_department_outlined,
      title: 'No campaigns found',
      subtitle: 'Try another filter or come back later for fresh offers.',
      cta: OutlinedButton(
        onPressed: onClearFilters,
        child: const Text('Clear filters'),
      ),
    );
  }
}

class _ErrorStrip extends StatelessWidget {
  const _ErrorStrip({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.onPrimaryContainer),
      ),
    );
  }
}

String _formatClock(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
