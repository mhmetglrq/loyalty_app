import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';

import 'merchants_mock_repository.dart';

final merchantsRepositoryProvider = Provider<MerchantsRepository>((ref) {
  return MockMerchantsRepository();
});

@immutable
class MerchantsSnapshot {
  const MerchantsSnapshot({required this.merchants, required this.loadedAt});

  final List<Merchant> merchants;
  final DateTime loadedAt;

  Merchant? merchantById(String merchantId) {
    for (final merchant in merchants) {
      if (merchant.id == merchantId) {
        return merchant;
      }
    }
    return null;
  }

  List<Merchant> merchantsForCity(String city) {
    return merchants
        .where((merchant) => merchant.city == city)
        .toList(growable: false);
  }

  List<String> cities() {
    return merchants
        .map((merchant) => merchant.city)
        .toSet()
        .toList(growable: false)
      ..sort();
  }

  List<Merchant> featuredMerchants() {
    return merchants
        .where(
          (merchant) =>
              merchant.imageUrl != null || merchant.phoneNumber != null,
        )
        .toList(growable: false);
  }

  MerchantsSnapshot copyWith({List<Merchant>? merchants, DateTime? loadedAt}) {
    return MerchantsSnapshot(
      merchants: List<Merchant>.unmodifiable(merchants ?? this.merchants),
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }
}

abstract class MerchantsRepository {
  MerchantsSnapshot get cachedSnapshot;

  Future<Result<MerchantsSnapshot>> fetchMerchants();

  Future<Result<Merchant>> fetchMerchant(String merchantId);
}
