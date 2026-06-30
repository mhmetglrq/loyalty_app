import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';

import '../models/campaign.dart';
import '../models/user_campaign_progress.dart';
import '../repositories/campaigns_mock_repository.dart';
import '../repositories/campaigns_repository.dart';

final campaignsRepositoryProvider = Provider<CampaignsRepository>((ref) {
  return MockCampaignsRepository();
});

final campaignsFilterProvider =
    StateNotifierProvider<CampaignsFilterNotifier, CampaignsFilter>((ref) {
      return CampaignsFilterNotifier();
    });

final campaignsNotifierProvider =
    AsyncNotifierProvider<CampaignsNotifier, CampaignsState>(
      CampaignsNotifier.new,
    );

enum CampaignsFilter { all, active, flash, endingSoon, completed }

extension CampaignsFilterX on CampaignsFilter {
  String get label => switch (this) {
    CampaignsFilter.all => 'All',
    CampaignsFilter.active => 'Active',
    CampaignsFilter.flash => 'Flash offers',
    CampaignsFilter.endingSoon => 'Ending soon',
    CampaignsFilter.completed => 'Completed',
  };

  bool matches(Campaign campaign) => switch (this) {
    CampaignsFilter.all => true,
    CampaignsFilter.active => campaign.isLive && !campaign.flashOffer,
    CampaignsFilter.flash => campaign.flashOffer && campaign.isLive,
    CampaignsFilter.endingSoon => campaign.isEndingSoon,
    CampaignsFilter.completed => campaign.progress >= 1.0 || campaign.isExpired,
  };
}

class CampaignsFilterNotifier extends StateNotifier<CampaignsFilter> {
  CampaignsFilterNotifier() : super(CampaignsFilter.all);

  void select(CampaignsFilter filter) {
    state = filter;
  }

  void clear() {
    state = CampaignsFilter.all;
  }
}

@immutable
class CampaignsState {
  const CampaignsState({
    required this.snapshot,
    required this.loadedAt,
    this.errorMessage,
    this.isRefreshing = false,
  });

  final CampaignsSnapshot snapshot;
  final DateTime loadedAt;
  final String? errorMessage;
  final bool isRefreshing;

  List<Campaign> get campaigns => snapshot.campaigns;

  List<UserCampaignProgress> get progressEntries => snapshot.progressEntries;

  Campaign? campaignById(String campaignId) =>
      snapshot.campaignById(campaignId);

  UserCampaignProgress? progressFor(String campaignId) =>
      snapshot.progressFor(campaignId);

  List<Campaign> flashOffers() => snapshot.flashOffers();

  List<Campaign> activeCampaigns() => snapshot.activeCampaigns();

  List<Campaign> completedCampaigns() => snapshot.completedCampaigns();

  CampaignsState copyWith({
    CampaignsSnapshot? snapshot,
    DateTime? loadedAt,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? isRefreshing,
  }) {
    return CampaignsState(
      snapshot: snapshot ?? this.snapshot,
      loadedAt: loadedAt ?? this.loadedAt,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  bool get hasError => errorMessage != null;
}

class CampaignsNotifier extends AsyncNotifier<CampaignsState> {
  @override
  Future<CampaignsState> build() async {
    return _loadCampaigns();
  }

  Future<void> refresh() async {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        current.copyWith(isRefreshing: true, clearErrorMessage: true),
      );
    } else {
      state = const AsyncLoading<CampaignsState>();
    }

    state = await AsyncValue.guard(_loadCampaigns);
  }

  Future<CampaignsState> _loadCampaigns() async {
    final repository = ref.read(campaignsRepositoryProvider);
    final result = await repository.fetchCampaigns();

    return switch (result) {
      Ok<CampaignsSnapshot>(:final value) => CampaignsState(
        snapshot: value,
        loadedAt: value.loadedAt,
      ),
      Err<CampaignsSnapshot>(:final failure) => _stateFromFailure(
        repository.cachedSnapshot,
        failure.message,
      ),
    };
  }

  CampaignsState _stateFromFailure(CampaignsSnapshot snapshot, String message) {
    if (snapshot.campaigns.isEmpty && snapshot.progressEntries.isEmpty) {
      throw StateError(message);
    }

    return CampaignsState(
      snapshot: snapshot,
      loadedAt: snapshot.loadedAt,
      errorMessage: message,
    );
  }
}
