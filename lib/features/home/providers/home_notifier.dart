import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';

import '../repositories/home_mock_repository.dart';
import '../repositories/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return MockHomeRepository();
});

final homeCarouselIndexProvider =
    StateNotifierProvider<HomeCarouselNotifier, int>((ref) {
      return HomeCarouselNotifier();
    });

final homeNotifierProvider = AsyncNotifierProvider<HomeNotifier, HomeDashboard>(
  HomeNotifier.new,
);

class HomeCarouselNotifier extends StateNotifier<int> {
  HomeCarouselNotifier() : super(0);

  void select(int index) {
    state = index < 0 ? 0 : index;
  }

  void reset() {
    state = 0;
  }
}

class HomeNotifier extends AsyncNotifier<HomeDashboard> {
  HomeDashboard? _cachedDashboard;

  @override
  Future<HomeDashboard> build() async {
    final dashboard = await _fetchDashboard();
    _cachedDashboard = dashboard;
    return dashboard;
  }

  Future<void> refresh() async {
    final previous = _cachedDashboard ?? state.valueOrNull;
    state = const AsyncLoading<HomeDashboard>();

    final result = await AsyncValue.guard(_fetchDashboard);
    if (result.hasError && previous != null) {
      state = AsyncData(previous);
      return;
    }

    state = result;
  }

  Future<HomeDashboard> _fetchDashboard() async {
    final result = await ref.read(homeRepositoryProvider).fetchDashboard();
    return switch (result) {
      Ok<HomeDashboard>(:final value) => value,
      Err<HomeDashboard>(:final failure) => switch (_cachedDashboard) {
        HomeDashboard dashboard => dashboard,
        null => throw failure,
      },
    };
  }
}
