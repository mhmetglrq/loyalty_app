import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/redeemed_reward.dart';
import 'package:loyalty_app/core/models/reward.dart';

import '../repositories/rewards_mock_repository.dart';
import '../repositories/rewards_repository.dart';
import 'my_rewards_notifier.dart';

final rewardsRepositoryProvider = Provider<RewardsRepository>((ref) {
  return MockRewardsRepository();
});

final rewardsFilterProvider =
    StateNotifierProvider<RewardsFilterNotifier, RewardsFilterState>((ref) {
      return RewardsFilterNotifier();
    });

final rewardsNotifierProvider =
    AsyncNotifierProvider<RewardsNotifier, RewardsCatalogState>(
      RewardsNotifier.new,
    );

class RewardsFilterState {
  const RewardsFilterState({this.category, this.query = ''});

  final RewardCategory? category;
  final String query;

  bool matches(Reward reward) {
    final normalizedQuery = query.trim().toLowerCase();
    final categoryMatches = category == null || reward.category == category;
    if (!categoryMatches) {
      return false;
    }

    if (normalizedQuery.isEmpty) {
      return true;
    }

    return reward.title.toLowerCase().contains(normalizedQuery) ||
        reward.description.toLowerCase().contains(normalizedQuery) ||
        (reward.partnerName?.toLowerCase().contains(normalizedQuery) ?? false);
  }

  RewardsFilterState copyWith({
    RewardCategory? category,
    bool clearCategory = false,
    String? query,
  }) {
    return RewardsFilterState(
      category: clearCategory ? null : category ?? this.category,
      query: query ?? this.query,
    );
  }
}

class RewardsFilterNotifier extends StateNotifier<RewardsFilterState> {
  RewardsFilterNotifier() : super(const RewardsFilterState());

  void selectCategory(RewardCategory? category) {
    if (state.category == category) {
      state = state.copyWith(clearCategory: true);
      return;
    }

    state = state.copyWith(category: category);
  }

  void updateQuery(String query) {
    state = state.copyWith(query: query);
  }

  void clear() {
    state = const RewardsFilterState();
  }
}

class RewardsCatalogState {
  const RewardsCatalogState({
    required this.balance,
    required this.rewards,
    required this.loadedAt,
    this.lastRedeemedReward,
    this.redeemingRewardId,
    this.errorMessage,
  });

  final int balance;
  final List<Reward> rewards;
  final DateTime loadedAt;
  final RedeemedReward? lastRedeemedReward;
  final String? redeemingRewardId;
  final String? errorMessage;

  static RewardsCatalogState initial() {
    return RewardsCatalogState(
      balance: 0,
      rewards: const <Reward>[],
      loadedAt: DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  RewardsCatalogState copyWith({
    int? balance,
    List<Reward>? rewards,
    DateTime? loadedAt,
    RedeemedReward? lastRedeemedReward,
    bool clearLastRedeemedReward = false,
    String? redeemingRewardId,
    bool clearRedeemingRewardId = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return RewardsCatalogState(
      balance: balance ?? this.balance,
      rewards: rewards ?? this.rewards,
      loadedAt: loadedAt ?? this.loadedAt,
      lastRedeemedReward: clearLastRedeemedReward
          ? null
          : lastRedeemedReward ?? this.lastRedeemedReward,
      redeemingRewardId: clearRedeemingRewardId
          ? null
          : redeemingRewardId ?? this.redeemingRewardId,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  bool canRedeem(Reward reward) {
    if (!reward.active || reward.isExpired) {
      return false;
    }
    if (reward.stock != null && reward.stock! <= 0) {
      return false;
    }
    return balance >= reward.pointsCost;
  }
}

class RewardsNotifier extends AsyncNotifier<RewardsCatalogState> {
  @override
  Future<RewardsCatalogState> build() async {
    return _loadState();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<RewardsCatalogState>();
    state = await AsyncValue.guard(_loadState);
  }

  Future<Result<RedeemedReward>> redeemReward(Reward reward) async {
    final repository = ref.read(rewardsRepositoryProvider);
    final currentState = state.valueOrNull ?? _snapshot(repository);

    state = AsyncData(
      currentState.copyWith(
        redeemingRewardId: reward.id,
        clearErrorMessage: true,
      ),
    );

    final result = await repository.redeemReward(reward.id);
    if (result is Ok<RedeemedReward>) {
      final redeemedReward = result.value;
      final updatedRewards = currentState.rewards
          .map(
            (item) => item.id == reward.id
                ? item.copyWith(
                    stock: item.stock == null ? null : item.stock! - 1,
                  )
                : item,
          )
          .toList(growable: false);

      final refreshedState = currentState.copyWith(
        balance: repository.balance,
        rewards: updatedRewards,
        lastRedeemedReward: redeemedReward,
        clearRedeemingRewardId: true,
        clearErrorMessage: true,
        loadedAt: DateTime.now(),
      );
      state = AsyncData(refreshedState);
      ref.invalidate(myRewardsNotifierProvider);
    } else {
      final failure = result.failure;
      state = AsyncData(
        currentState.copyWith(
          clearRedeemingRewardId: true,
          errorMessage: failure.message,
        ),
      );
    }

    return result;
  }

  Future<RewardsCatalogState> _loadState() async {
    final repository = ref.read(rewardsRepositoryProvider);
    final result = await repository.fetchCatalog();

    return switch (result) {
      Ok<List<Reward>>(value: final rewards) => RewardsCatalogState(
        balance: repository.balance,
        rewards: rewards,
        loadedAt: DateTime.now(),
      ),
      Err<List<Reward>>(failure: final failure) => RewardsCatalogState(
        balance: repository.balance,
        rewards: repository.cachedCatalog,
        loadedAt: DateTime.now(),
        errorMessage: failure.message,
      ),
    };
  }

  RewardsCatalogState _snapshot(RewardsRepository repository) {
    return state.valueOrNull ??
        RewardsCatalogState(
          balance: repository.balance,
          rewards: repository.cachedCatalog,
          loadedAt: DateTime.now(),
        );
  }
}
