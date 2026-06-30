import 'dart:math' as math;

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/redeemed_reward.dart';
import 'package:loyalty_app/core/models/reward.dart';

import 'rewards_repository.dart';

class MockRewardsRepository implements RewardsRepository {
  MockRewardsRepository({
    math.Random? random,
    DateTime Function()? now,
    this.minLatency = const Duration(milliseconds: 220),
    this.maxLatency = const Duration(milliseconds: 460),
    this.networkFailureRate = 0,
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

    _catalog = _seedCatalog();
    _redeemedRewards = _seedRedeemedRewards();
  }

  final math.Random _random;
  final DateTime Function() _now;
  final Duration minLatency;
  final Duration maxLatency;
  final double networkFailureRate;

  late final List<Reward> _catalog;
  late final List<RedeemedReward> _redeemedRewards;
  int _balance = 3240;

  @override
  int get balance => _balance;

  @override
  List<Reward> get cachedCatalog => List<Reward>.unmodifiable(_catalog);

  @override
  List<RedeemedReward> get cachedRedeemedRewards =>
      List<RedeemedReward>.unmodifiable(_redeemedRewards);

  @override
  Future<Result<List<Reward>>> fetchCatalog() async {
    await _simulateLatency();
    final failure = _maybeFailure('catalog');
    if (failure != null) {
      return Err<List<Reward>>(failure);
    }

    _syncExpiredRewards();
    return Ok<List<Reward>>(cachedCatalog);
  }

  @override
  Future<Result<Reward>> fetchReward(String rewardId) async {
    await _simulateLatency();
    final failure = _maybeFailure('reward detail');
    if (failure != null) {
      return Err<Reward>(failure);
    }

    final reward = _catalog.where((item) => item.id == rewardId).firstOrNull;
    if (reward == null) {
      return const Err<Reward>(
        NotFoundFailure(message: 'The selected reward was not found.'),
      );
    }
    return Ok<Reward>(reward);
  }

  @override
  Future<Result<List<RedeemedReward>>> fetchRedeemedRewards() async {
    await _simulateLatency();
    final failure = _maybeFailure('redeemed rewards');
    if (failure != null) {
      return Err<List<RedeemedReward>>(failure);
    }

    _syncExpiredRewards();
    return Ok<List<RedeemedReward>>(cachedRedeemedRewards);
  }

  @override
  Future<Result<RedeemedReward>> redeemReward(String rewardId) async {
    await _simulateLatency();
    final failure = _maybeFailure('redeem');
    if (failure != null) {
      return Err<RedeemedReward>(failure);
    }

    final index = _catalog.indexWhere((reward) => reward.id == rewardId);
    if (index == -1) {
      return const Err<RedeemedReward>(
        NotFoundFailure(message: 'The selected reward was not found.'),
      );
    }

    final reward = _catalog[index];
    if (!reward.active) {
      return const Err<RedeemedReward>(
        ValidationFailure(message: 'This reward is currently unavailable.'),
      );
    }
    if (reward.isExpired) {
      return const Err<RedeemedReward>(
        ValidationFailure(message: 'This reward has expired.'),
      );
    }
    if (reward.stock != null && reward.stock! <= 0) {
      return const Err<RedeemedReward>(
        ValidationFailure(message: 'This reward is out of stock.'),
      );
    }
    if (_balance < reward.pointsCost) {
      return const Err<RedeemedReward>(
        ValidationFailure(message: 'You do not have enough points.'),
      );
    }

    final redeemedAt = _now();
    final expiresAt = redeemedAt.add(const Duration(days: 7));
    final redeemedReward = RedeemedReward(
      id: 'redeemed_${reward.id}_${redeemedAt.microsecondsSinceEpoch}',
      rewardId: reward.id,
      title: reward.title,
      redeemedAt: redeemedAt,
      expiresAt: expiresAt,
      status: RedeemedRewardStatus.active,
      redemptionCode: _buildRedemptionCode(reward),
      partnerName: reward.partnerName,
      notes: reward.description,
    );

    _balance = math.max(0, _balance - reward.pointsCost);
    _catalog[index] = reward.copyWith(
      stock: reward.stock == null ? null : math.max(0, reward.stock! - 1),
    );
    _redeemedRewards.insert(0, redeemedReward);
    return Ok<RedeemedReward>(redeemedReward);
  }

  @override
  Future<Result<RedeemedReward>> markRewardUsed(String redeemedRewardId) async {
    await _simulateLatency();
    final failure = _maybeFailure('mark used');
    if (failure != null) {
      return Err<RedeemedReward>(failure);
    }

    final index = _redeemedRewards.indexWhere(
      (reward) => reward.id == redeemedRewardId,
    );
    if (index == -1) {
      return const Err<RedeemedReward>(
        NotFoundFailure(message: 'Redeemed reward not found.'),
      );
    }

    final current = _redeemedRewards[index];
    final updated = current.copyWith(status: RedeemedRewardStatus.used);
    _redeemedRewards[index] = updated;
    return Ok<RedeemedReward>(updated);
  }

  Future<void> _simulateLatency() async {
    final minMillis = minLatency.inMilliseconds;
    final maxMillis = maxLatency.inMilliseconds;
    final delay = minMillis + _random.nextInt(maxMillis - minMillis + 1);
    await Future<void>.delayed(Duration(milliseconds: delay));
  }

  AppFailure? _maybeFailure(String scope) {
    if (networkFailureRate <= 0) {
      return null;
    }

    if (_random.nextDouble() >= networkFailureRate) {
      return null;
    }

    return NetworkFailure(
      message: 'Unable to load rewards $scope. Please try again.',
    );
  }

  void _syncExpiredRewards() {
    final now = _now();
    for (var i = 0; i < _redeemedRewards.length; i++) {
      final reward = _redeemedRewards[i];
      if (reward.status == RedeemedRewardStatus.active &&
          now.isAfter(reward.expiresAt)) {
        _redeemedRewards[i] = reward.copyWith(
          status: RedeemedRewardStatus.expired,
        );
      }
    }
  }

  List<Reward> _seedCatalog() {
    final now = _now();
    return <Reward>[
      Reward(
        id: 'reward_gift_mug',
        title: 'Legend Mug',
        description: 'A premium ceramic mug for your daily ritual.',
        category: RewardCategory.gift,
        pointsCost: 450,
        imageUrl: 'legend_mug',
        active: true,
        createdAt: now.subtract(const Duration(days: 18)),
        stock: 24,
        partnerName: 'Vault Atelier',
      ),
      Reward(
        id: 'reward_discount_dine',
        title: 'Dinner Discount',
        description: 'Save 20% on your next order at select restaurants.',
        category: RewardCategory.discount,
        pointsCost: 300,
        imageUrl: 'dinner_discount',
        active: true,
        createdAt: now.subtract(const Duration(days: 15)),
        stock: 54,
        partnerName: 'Silver Spoon Bistro',
      ),
      Reward(
        id: 'reward_voucher_coffee',
        title: 'Coffee Voucher',
        description: 'Redeem for a handcrafted drink on your next visit.',
        category: RewardCategory.voucher,
        pointsCost: 180,
        imageUrl: 'coffee_voucher',
        active: true,
        createdAt: now.subtract(const Duration(days: 12)),
        stock: 80,
        partnerName: 'Night Roast Coffee',
      ),
      Reward(
        id: 'reward_experience_lounge',
        title: 'VIP Lounge Pass',
        description: 'Exclusive access to the Platinum lounge for one day.',
        category: RewardCategory.experience,
        pointsCost: 1200,
        imageUrl: 'vip_lounge',
        active: true,
        createdAt: now.subtract(const Duration(days: 11)),
        stock: 8,
        partnerName: 'Vault Collection',
      ),
      Reward(
        id: 'reward_gift_tumbler',
        title: 'Insulated Tumbler',
        description: 'Keep your drinks hot or cold on the move.',
        category: RewardCategory.gift,
        pointsCost: 520,
        imageUrl: 'insulated_tumbler',
        active: true,
        createdAt: now.subtract(const Duration(days: 7)),
        stock: 31,
        partnerName: 'Forge Goods',
      ),
      Reward(
        id: 'reward_discount_shoes',
        title: 'Footwear Bonus',
        description: 'Get an instant 15% discount at the checkout.',
        category: RewardCategory.discount,
        pointsCost: 260,
        imageUrl: 'footwear_bonus',
        active: true,
        createdAt: now.subtract(const Duration(days: 10)),
        stock: 45,
        partnerName: 'Arcade Walk',
      ),
      Reward(
        id: 'reward_voucher_spa',
        title: 'Spa Voucher',
        description: 'A soothing escape with a premium treatment voucher.',
        category: RewardCategory.voucher,
        pointsCost: 880,
        imageUrl: 'spa_voucher',
        active: true,
        createdAt: now.subtract(const Duration(days: 4)),
        stock: 15,
        partnerName: 'Aurora Spa',
      ),
      Reward(
        id: 'reward_experience_masterclass',
        title: 'Masterclass Invite',
        description: 'Join a limited-seat culinary masterclass event.',
        category: RewardCategory.experience,
        pointsCost: 1600,
        imageUrl: 'masterclass_invite',
        active: true,
        createdAt: now.subtract(const Duration(days: 2)),
        stock: 4,
        partnerName: 'Chef Guild',
      ),
    ];
  }

  List<RedeemedReward> _seedRedeemedRewards() {
    final now = _now();
    return <RedeemedReward>[
      RedeemedReward(
        id: 'redeemed_reward_voucher_coffee_seed',
        rewardId: 'reward_voucher_coffee',
        title: 'Coffee Voucher',
        redeemedAt: now.subtract(const Duration(hours: 2)),
        expiresAt: now.add(const Duration(days: 6, hours: 22)),
        status: RedeemedRewardStatus.active,
        redemptionCode: 'LP-CAFE-1288',
        partnerName: 'Night Roast Coffee',
        notes: 'Show at checkout for a free drink.',
      ),
      RedeemedReward(
        id: 'redeemed_reward_discount_dine_seed',
        rewardId: 'reward_discount_dine',
        title: 'Dinner Discount',
        redeemedAt: now.subtract(const Duration(days: 4)),
        expiresAt: now.add(const Duration(days: 3)),
        status: RedeemedRewardStatus.used,
        redemptionCode: 'LP-DINE-4410',
        partnerName: 'Silver Spoon Bistro',
        notes: 'Used during an evening reservation.',
      ),
      RedeemedReward(
        id: 'redeemed_reward_gift_mug_seed',
        rewardId: 'reward_gift_mug',
        title: 'Legend Mug',
        redeemedAt: now.subtract(const Duration(days: 11)),
        expiresAt: now.subtract(const Duration(days: 2)),
        status: RedeemedRewardStatus.expired,
        redemptionCode: 'LP-MUG-7781',
        partnerName: 'Vault Atelier',
        notes: 'Claim period has closed.',
      ),
    ];
  }

  String _buildRedemptionCode(Reward reward) {
    final prefix = reward.category.name.substring(0, 3).toUpperCase();
    final suffix = (_random.nextInt(9000) + 1000).toString();
    return 'LP-$prefix-$suffix';
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    if (isEmpty) {
      return null;
    }
    return first;
  }
}
