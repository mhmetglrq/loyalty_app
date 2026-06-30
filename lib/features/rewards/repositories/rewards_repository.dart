import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/redeemed_reward.dart';
import 'package:loyalty_app/core/models/reward.dart';

import 'rewards_mock_repository.dart';

final rewardsRepositoryProvider = Provider<RewardsRepository>((ref) {
  return MockRewardsRepository();
});

abstract class RewardsRepository {
  int get balance;

  List<Reward> get cachedCatalog;

  List<RedeemedReward> get cachedRedeemedRewards;

  Future<Result<List<Reward>>> fetchCatalog();

  Future<Result<Reward>> fetchReward(String rewardId);

  Future<Result<List<RedeemedReward>>> fetchRedeemedRewards();

  Future<Result<RedeemedReward>> redeemReward(String rewardId);

  Future<Result<RedeemedReward>> markRewardUsed(String redeemedRewardId);
}
