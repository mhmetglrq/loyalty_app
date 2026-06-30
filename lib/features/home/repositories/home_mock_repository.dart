import 'dart:math' as math;

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/campaign.dart';
import 'package:loyalty_app/core/models/points_account.dart';

import '../models/activity_item.dart';
import 'home_repository.dart';

class MockHomeRepository implements HomeRepository {
  MockHomeRepository({
    math.Random? random,
    DateTime Function()? now,
    this.minLatency = const Duration(milliseconds: 220),
    this.maxLatency = const Duration(milliseconds: 480),
    this.networkFailureRate = 0,
    this.emptyActivities = false,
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

    _dashboard = _seedDashboard();
  }

  final math.Random _random;
  final DateTime Function() _now;
  final Duration minLatency;
  final Duration maxLatency;
  final double networkFailureRate;
  final bool emptyActivities;
  final bool emptyCampaigns;

  late HomeDashboard _dashboard;

  @override
  Future<Result<HomeDashboard>> fetchDashboard() async {
    await _simulateLatency();

    final failure = _maybeFailure();
    if (failure != null) {
      return Err(failure);
    }

    _advanceDashboard();
    return Ok(_dashboard);
  }

  Future<void> _simulateLatency() async {
    final minMillis = minLatency.inMilliseconds;
    final maxMillis = maxLatency.inMilliseconds;
    final delay = minMillis + _random.nextInt(maxMillis - minMillis + 1);
    await Future<void>.delayed(Duration(milliseconds: delay));
  }

  AppFailure? _maybeFailure() {
    if (networkFailureRate <= 0) {
      return null;
    }

    if (_random.nextDouble() >= networkFailureRate) {
      return null;
    }

    return const NetworkFailure(message: 'Unable to load the home vault.');
  }

  HomeDashboard _seedDashboard() {
    final now = _now();
    final campaigns = emptyCampaigns
        ? const <Campaign>[]
        : <Campaign>[
            Campaign(
              id: 'camp_weekend_dine',
              title: 'Weekend Feast',
              description:
                  'Spend more this weekend to unlock a premium dessert voucher.',
              startsAt: now.subtract(const Duration(days: 3)),
              endsAt: now.add(const Duration(days: 6)),
              pointsGoal: 500,
              currentPoints: 320,
              imageUrl: 'camp_weekend_dine',
              partnerName: 'Silver Spoon Bistro',
              rewardDescription: 'Free dessert voucher',
            ),
            Campaign(
              id: 'camp_coffee_run',
              title: 'Daily Brew Streak',
              description:
                  'Keep your coffee streak active and unlock bonus points.',
              startsAt: now.subtract(const Duration(days: 1)),
              endsAt: now.add(const Duration(days: 14)),
              pointsGoal: 1200,
              currentPoints: 690,
              imageUrl: 'camp_coffee_run',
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
              imageUrl: 'camp_platinum_path',
              partnerName: 'Vault Collection',
              rewardDescription: 'VIP redemption bundle',
            ),
          ];

    final activities = emptyActivities
        ? const <ActivityItem>[]
        : <ActivityItem>[
            ActivityItem(
              id: 'act_earn_01',
              kind: ActivityKind.earn,
              title: 'Merchant scan complete',
              subtitle: 'Silver Spoon Bistro added points to your balance.',
              pointsDelta: 180,
              createdAt: now.subtract(const Duration(minutes: 18)),
              merchantName: 'Silver Spoon Bistro',
              referenceCode: 'QR-8821',
            ),
            ActivityItem(
              id: 'act_bonus_02',
              kind: ActivityKind.bonus,
              title: 'Campaign milestone',
              subtitle: 'Weekend Feast bonus reward unlocked.',
              pointsDelta: 75,
              createdAt: now.subtract(const Duration(hours: 3)),
              referenceCode: 'CAMP-314',
            ),
            ActivityItem(
              id: 'act_spend_03',
              kind: ActivityKind.spend,
              title: 'Reward redeemed',
              subtitle: 'Premium coffee voucher redeemed from the vault.',
              pointsDelta: -120,
              createdAt: now.subtract(const Duration(hours: 6)),
              referenceCode: 'RWD-561',
            ),
            ActivityItem(
              id: 'act_tier_04',
              kind: ActivityKind.tier,
              title: 'Tier upgraded',
              subtitle: 'You moved closer to the next reward tier.',
              pointsDelta: 0,
              createdAt: now.subtract(const Duration(days: 1)),
            ),
            ActivityItem(
              id: 'act_campaign_05',
              kind: ActivityKind.campaign,
              title: 'Flash offer opened',
              subtitle: 'A limited-time campaign boosted your progress.',
              pointsDelta: 40,
              createdAt: now.subtract(const Duration(days: 1, hours: 5)),
            ),
          ];

    return HomeDashboard(
      memberName: 'Aylin Kaya',
      pointsAccount: PointsAccount(
        userId: 'user_home_001',
        balance: 3240,
        lifetimeEarned: 5480,
        lifetimeRedeemed: 2240,
        tier: LoyaltyTier.gold,
        updatedAt: now,
      ),
      campaigns: List<Campaign>.unmodifiable(campaigns),
      activities: List<ActivityItem>.unmodifiable(activities),
      lastSyncedAt: now,
    );
  }

  void _advanceDashboard() {
    final now = _now();
    final account = _dashboard.pointsAccount;
    final earnedDelta = 20 + _random.nextInt(45);
    final redeemedDelta = _random.nextBool() ? 0 : _random.nextInt(12);

    final updatedBalance = math.max(
      0,
      account.balance + earnedDelta - redeemedDelta,
    );
    final updatedAccount = account.copyWith(
      balance: updatedBalance,
      lifetimeEarned: account.lifetimeEarned + earnedDelta,
      lifetimeRedeemed: account.lifetimeRedeemed + redeemedDelta,
      tier: _tierForBalance(updatedBalance),
      updatedAt: now,
    );

    final updatedCampaigns = _dashboard.campaigns
        .map((campaign) {
          if (campaign.isExpired || campaign.progress >= 1.0) {
            return campaign.copyWith(currentPoints: campaign.pointsGoal);
          }

          final bump = 8 + _random.nextInt(35);
          return campaign.copyWith(
            currentPoints: math.min(
              campaign.pointsGoal,
              campaign.currentPoints + bump,
            ),
          );
        })
        .toList(growable: false);

    final activeCampaign = updatedCampaigns.isEmpty
        ? null
        : updatedCampaigns.firstWhere(
            (campaign) => !campaign.isExpired && campaign.progress < 1.0,
            orElse: () => updatedCampaigns.first,
          );

    final updatedActivities = List<ActivityItem>.of(_dashboard.activities);
    updatedActivities.insert(
      0,
      ActivityItem(
        id: 'act_live_${now.microsecondsSinceEpoch}',
        kind: redeemedDelta > 0 ? ActivityKind.spend : ActivityKind.earn,
        title: redeemedDelta > 0 ? 'Reward redemption' : 'Points earned',
        subtitle: activeCampaign == null
            ? 'Your balance was refreshed from the vault.'
            : 'Progress updated for ${activeCampaign.title}.',
        pointsDelta: redeemedDelta > 0 ? -redeemedDelta : earnedDelta,
        createdAt: now,
        merchantName: activeCampaign?.partnerName,
        referenceCode: 'LIVE-${now.millisecondsSinceEpoch % 10000}',
      ),
    );

    _dashboard = _dashboard.copyWith(
      pointsAccount: updatedAccount,
      campaigns: updatedCampaigns,
      activities: updatedActivities.take(8).toList(growable: false),
      lastSyncedAt: now,
    );
  }

  LoyaltyTier _tierForBalance(int balance) {
    if (balance >= 5000) {
      return LoyaltyTier.platinum;
    }
    if (balance >= 2000) {
      return LoyaltyTier.gold;
    }
    if (balance >= 500) {
      return LoyaltyTier.silver;
    }
    return LoyaltyTier.bronze;
  }
}
