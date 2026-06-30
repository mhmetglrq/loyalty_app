import '../domain/tier_model.dart';
import '../domain/tier_repository.dart';

class TierRepositoryImpl implements TierRepository {
  const TierRepositoryImpl();

  @override
  Future<TierModel> fetchTierProgress() async {
    return TierModel.sample();
  }
}
