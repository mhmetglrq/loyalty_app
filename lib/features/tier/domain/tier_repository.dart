import 'tier_model.dart';

abstract class TierRepository {
  Future<TierModel> fetchTierProgress();
}
