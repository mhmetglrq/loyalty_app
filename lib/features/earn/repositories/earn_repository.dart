import 'package:loyalty_app/core/error/result.dart';

import '../models/earn_result.dart';

abstract class EarnRepository {
  int get currentBalance;

  List<EarnMerchant> get cachedMerchants;

  Future<Result<List<EarnMerchant>>> fetchFeaturedMerchants();

  Future<Result<EarnMerchant>> previewMerchantCode(String merchantCode);

  Future<Result<EarnResult>> confirmEarn({
    required EarnMerchant merchant,
    required EarnScanSource source,
  });
}
