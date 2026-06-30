import 'dart:math' as math;

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/utils/latency_simulator.dart';

import '../models/campaign.dart';
import '../models/user_campaign_progress.dart';
import 'campaigns_repository.dart';

class MockCampaignsRepository implements CampaignsRepository {
  MockCampaignsRepository({
    math.Random? random,
    DateTime Function()? now,
    this.minLatency = const Duration(milliseconds: 220),
    this.maxLatency = const Duration(milliseconds: 500),
    this.networkFailureRate = 0,
    this.emptyCampaigns = false,
  }) : _random = random ?? math.Random(),
       _now = now ?? DateTime.now {
    if (maxLatency < minLatency) {
      throw ArgumentError.value(
        maxLatency,
        'maxLatency',
        'Must be greater than or equal to minLatency.',
      );
    }
    if (networkFailureRate < 0 || networkFailureRate > 1) {
      throw ArgumentError.value(
        networkFailureRate,
        'networkFailureRate',
        'Must be between 0 and 1.',
      );
    }

    _latency = LatencySimulator(
      random: _random,
      minLatency: minLatency,
      maxLatency: maxLatency,
      failureRate: 0,
    );
    _campaigns = _seedCampaigns();
    _progressEntries = _seedProgressEntries();
  }

  final math.Random _random;
  final DateTime Function() _now;
  final Duration minLatency;
  final Duration maxLatency;
  final double networkFailureRate;
  final bool emptyCampaigns;

  late final LatencySimulator _latency;
  late List<Campaign> _campaigns;
  late List<UserCampaignProgress> _progressEntries;

  @override
  CampaignsSnapshot get cachedSnapshot => CampaignsSnapshot(
    campaigns: List<Campaign>.unmodifiable(_campaigns),
    progressEntries: List<UserCampaignProgress>.unmodifiable(_progressEntries),
    loadedAt: _now(),
  );

  @override
  Future<Result<CampaignsSnapshot>> fetchCampaigns() async {
    await _simulateLatency();

    final failure = _maybeFailure('campaigns');
    if (failure != null) {
      return Err<CampaignsSnapshot>(failure);
    }

    _advanceCampaigns();
    return Ok<CampaignsSnapshot>(cachedSnapshot);
  }

  @override
  Future<Result<Campaign>> fetchCampaign(String campaignId) async {
    await _simulateLatency();

    final failure = _maybeFailure('campaign detail');
    if (failure != null) {
      return Err<Campaign>(failure);
    }

    _advanceCampaigns();
    final campaign = _campaigns
        .where((item) => item.id == campaignId)
        .firstOrNull;
    if (campaign == null) {
      return const Err<Campaign>(
        NotFoundFailure(message: 'The selected campaign was not found.'),
      );
    }

    return Ok<Campaign>(campaign);
  }

  Future<void> _simulateLatency() async {
    await Future<void>.delayed(_latency.nextDelay());
  }

  AppFailure? _maybeFailure(String scope) {
    if (networkFailureRate <= 0) {
      return null;
    }

    if (_random.nextDouble() >= networkFailureRate) {
      return null;
    }

    return NetworkFailure(message: 'Unable to load $scope. Please try again.');
  }

  void _advanceCampaigns() {
    final now = _now();
    final updatedCampaigns = <Campaign>[];
    final updatedProgress = <UserCampaignProgress>[];

    for (var index = 0; index < _campaigns.length; index++) {
      final campaign = _campaigns[index];
      final progress = _progressEntries[index];

      if (campaign.isExpired) {
        updatedCampaigns.add(
          campaign.copyWith(currentPoints: campaign.pointsGoal),
        );
        updatedProgress.add(
          progress.copyWith(
            pointsEarned: progress.pointsNeeded,
            isUnlocked: true,
            updatedAt: now,
          ),
        );
        continue;
      }

      final shouldAdvance =
          campaign.isLive && campaign.currentPoints < campaign.pointsGoal;
      final bump = shouldAdvance ? 12 + _random.nextInt(34) : 0;
      final updatedPoints = shouldAdvance
          ? math.min(campaign.pointsGoal, campaign.currentPoints + bump)
          : campaign.currentPoints;
      final unlocked = updatedPoints >= campaign.pointsGoal;

      updatedCampaigns.add(
        campaign.copyWith(
          currentPoints: updatedPoints,
          endsAt: campaign.flashOffer && campaign.remainingDuration.inHours <= 1
              ? now.add(const Duration(minutes: 35))
              : campaign.endsAt,
        ),
      );
      updatedProgress.add(
        progress.copyWith(
          pointsEarned: updatedPoints,
          isUnlocked: unlocked,
          updatedAt: now,
        ),
      );
    }

    _campaigns = updatedCampaigns;
    _progressEntries = updatedProgress;
  }

  List<Campaign> _seedCampaigns() {
    if (emptyCampaigns) {
      return <Campaign>[];
    }

    final now = _now();
    return <Campaign>[
      Campaign(
        id: 'camp_weekend_feast',
        title: 'Weekend Feast',
        description:
            'Spend through the weekend to unlock a premium dessert voucher.',
        startsAt: now.subtract(const Duration(days: 3)),
        endsAt: now.add(const Duration(days: 6)),
        pointsGoal: 500,
        currentPoints: 320,
        imageUrl: 'campaign_weekend_feast',
        partnerName: 'Silver Spoon Bistro',
        rewardDescription: 'Free dessert voucher',
      ),
      Campaign(
        id: 'camp_daily_brew',
        title: 'Daily Brew Streak',
        description:
            'Keep your coffee streak active and unlock a burst of bonus points.',
        startsAt: now.subtract(const Duration(days: 1)),
        endsAt: now.add(const Duration(days: 14)),
        pointsGoal: 1200,
        currentPoints: 690,
        imageUrl: 'campaign_daily_brew',
        flashOffer: true,
        partnerName: 'Night Roast Coffee',
        rewardDescription: '2x points on drinks',
      ),
      Campaign(
        id: 'camp_platinum_path',
        title: 'Platinum Path',
        description:
            'Top up your balance to unlock a platinum-only concierge reward.',
        startsAt: now.subtract(const Duration(days: 8)),
        endsAt: now.add(const Duration(days: 21)),
        pointsGoal: 2000,
        currentPoints: 1485,
        imageUrl: 'campaign_platinum_path',
        partnerName: 'Vault Collection',
        rewardDescription: 'VIP redemption bundle',
      ),
      Campaign(
        id: 'camp_moonlight_fulfilment',
        title: 'Moonlight Fulfilment',
        description:
            'Meet the target before midnight to claim an instant merchant boost.',
        startsAt: now.subtract(const Duration(days: 2)),
        endsAt: now.add(const Duration(hours: 11)),
        pointsGoal: 850,
        currentPoints: 705,
        imageUrl: 'campaign_moonlight_fulfilment',
        flashOffer: true,
        partnerName: 'Arcade Walk',
        rewardDescription: '15% checkout discount',
      ),
      Campaign(
        id: 'camp_luxe_launch',
        title: 'Luxe Launch',
        description:
            'A seasonal launch campaign with a limited merchant bundle reward.',
        startsAt: now.subtract(const Duration(days: 10)),
        endsAt: now.add(const Duration(days: 2)),
        pointsGoal: 950,
        currentPoints: 950,
        imageUrl: 'campaign_luxe_launch',
        partnerName: 'Forge Goods',
        rewardDescription: 'Priority merchant bundle',
      ),
    ];
  }

  List<UserCampaignProgress> _seedProgressEntries() {
    if (emptyCampaigns) {
      return <UserCampaignProgress>[];
    }

    final now = _now();
    return _campaigns
        .map(
          (campaign) => UserCampaignProgress(
            userId: 'user_loyalty_001',
            campaignId: campaign.id,
            pointsEarned: campaign.currentPoints,
            pointsNeeded: campaign.pointsGoal,
            isUnlocked: campaign.currentPoints >= campaign.pointsGoal,
            updatedAt: now,
          ),
        )
        .toList(growable: false);
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) {
      return null;
    }
    return iterator.current;
  }
}
