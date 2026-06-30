import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tier_repository_impl.dart';
import '../domain/tier_model.dart';
import '../domain/tier_repository.dart';

final tierRepositoryProvider = Provider<TierRepository>((ref) {
  return const TierRepositoryImpl();
});

final tierNotifierProvider =
    StateNotifierProvider<TierNotifier, AsyncValue<TierModel>>((ref) {
      return TierNotifier(ref.read(tierRepositoryProvider));
    });

class TierNotifier extends StateNotifier<AsyncValue<TierModel>> {
  TierNotifier(this._repository) : super(const AsyncLoading<TierModel>()) {
    load();
  }

  final TierRepository _repository;

  Future<void> load() async {
    state = const AsyncLoading<TierModel>();
    try {
      final model = await _repository.fetchTierProgress();
      state = AsyncData(model);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
