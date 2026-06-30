import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/redeemed_reward.dart';

import '../repositories/rewards_repository.dart';

final myRewardsFilterProvider =
    StateNotifierProvider<MyRewardsFilterNotifier, RedeemedRewardStatus>((ref) {
      return MyRewardsFilterNotifier();
    });

final myRewardsNotifierProvider =
    AsyncNotifierProvider<MyRewardsNotifier, List<RedeemedReward>>(
      MyRewardsNotifier.new,
    );

class MyRewardsFilterNotifier extends StateNotifier<RedeemedRewardStatus> {
  MyRewardsFilterNotifier() : super(RedeemedRewardStatus.active);

  void select(RedeemedRewardStatus status) {
    state = status;
  }
}

class MyRewardsNotifier extends AsyncNotifier<List<RedeemedReward>> {
  @override
  Future<List<RedeemedReward>> build() async {
    return _loadRewards();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<RedeemedReward>>();
    state = await AsyncValue.guard(_loadRewards);
  }

  Future<Result<RedeemedReward>> markAsUsed(String redeemedRewardId) async {
    final repository = ref.read(rewardsRepositoryProvider);
    final result = await repository.markRewardUsed(redeemedRewardId);
    if (result is Ok<RedeemedReward>) {
      ref.invalidateSelf();
    }
    return result;
  }

  Future<List<RedeemedReward>> _loadRewards() async {
    final repository = ref.read(rewardsRepositoryProvider);
    final result = await repository.fetchRedeemedRewards();
    if (result is Ok<List<RedeemedReward>>) {
      return result.value;
    }

    return repository.cachedRedeemedRewards;
  }
}
