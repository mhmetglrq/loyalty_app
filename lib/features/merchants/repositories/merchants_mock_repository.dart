import 'dart:math';

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/utils/latency_simulator.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';

import 'merchants_repository.dart';

class MockMerchantsRepository implements MerchantsRepository {
  MockMerchantsRepository({
    LatencySimulator? simulator,
    List<Merchant>? merchants,
  }) : _simulator = simulator ?? LatencySimulator(failureRate: 0.08),
       _snapshot = MerchantsSnapshot(
         merchants: List<Merchant>.unmodifiable(merchants ?? _seedMerchants()),
         loadedAt: DateTime.now(),
       ) {
    for (final merchant in _snapshot.merchants) {
      _merchantById[merchant.id] = merchant;
    }
  }

  final LatencySimulator _simulator;
  final Map<String, Merchant> _merchantById = <String, Merchant>{};
  MerchantsSnapshot _snapshot;

  @override
  MerchantsSnapshot get cachedSnapshot => _snapshot;

  @override
  Future<Result<MerchantsSnapshot>> fetchMerchants() async {
    final result = await _simulator.run<MerchantsSnapshot>(() {
      return _snapshot.copyWith(
        loadedAt: DateTime.now(),
        merchants: List<Merchant>.unmodifiable(_merchantById.values.toList()),
      );
    });

    if (result is Ok<MerchantsSnapshot>) {
      _snapshot = result.value;
      return Ok(_snapshot);
    }

    return Err(result.failure);
  }

  @override
  Future<Result<Merchant>> fetchMerchant(String merchantId) async {
    final normalizedId = merchantId.trim();
    if (normalizedId.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Select a merchant to continue.'),
      );
    }

    final result = await _simulator.run<Merchant?>(() {
      return _merchantById[normalizedId];
    });

    return switch (result) {
      Ok<Merchant?>(value: final merchant?) => Ok(merchant),
      Ok<Merchant?>(value: null) => const Err(
        NotFoundFailure(message: 'Merchant not found.'),
      ),
      Err<Merchant?>(failure: final failure) => Err(failure),
    };
  }

  static List<Merchant> _seedMerchants() {
    return <Merchant>[
      const Merchant(
        id: 'mkt-001',
        name: 'Northern Lights Cafe',
        address: 'Beyoğlu Ave. 18',
        city: 'Istanbul',
        latitude: 41.0344,
        longitude: 28.9769,
        earnRate: 2.0,
        openingHours: '08:00 - 23:00',
        phoneNumber: '+90 212 555 0101',
      ),
      const Merchant(
        id: 'mkt-002',
        name: 'Golden Grain Market',
        address: 'Kadıköy Square 7',
        city: 'Istanbul',
        latitude: 40.9905,
        longitude: 29.0270,
        earnRate: 1.5,
        openingHours: '09:00 - 22:00',
        phoneNumber: '+90 216 555 0102',
      ),
      const Merchant(
        id: 'mkt-003',
        name: 'Platinum Pharmacy',
        address: 'Kızılay Boulevard 52',
        city: 'Ankara',
        latitude: 39.9208,
        longitude: 32.8541,
        earnRate: 1.0,
        openingHours: '08:30 - 20:30',
        phoneNumber: '+90 312 555 0103',
      ),
      const Merchant(
        id: 'mkt-004',
        name: 'Amber Boutique',
        address: 'Alsancak Street 14',
        city: 'Izmir',
        latitude: 38.4374,
        longitude: 27.1462,
        earnRate: 2.5,
        openingHours: '10:00 - 21:00',
        phoneNumber: '+90 232 555 0104',
      ),
      const Merchant(
        id: 'mkt-005',
        name: 'Crescent Books',
        address: 'Muratpaşa Lane 9',
        city: 'Antalya',
        latitude: 36.8969,
        longitude: 30.7133,
        earnRate: 1.8,
        openingHours: '09:00 - 22:00',
        phoneNumber: '+90 242 555 0105',
      ),
      const Merchant(
        id: 'mkt-006',
        name: 'Vault Bistro',
        address: 'Nilüfer Plaza 3',
        city: 'Bursa',
        latitude: 40.1939,
        longitude: 29.0609,
        earnRate: 2.2,
        openingHours: '07:30 - 00:00',
        phoneNumber: '+90 224 555 0106',
      ),
      const Merchant(
        id: 'mkt-007',
        name: 'Runestone Fuel',
        address: 'Marmara Highway Exit 12',
        city: 'Istanbul',
        latitude: 41.0505,
        longitude: 28.8826,
        earnRate: 0.8,
        openingHours: '24/7',
        phoneNumber: '+90 212 555 0107',
      ),
      const Merchant(
        id: 'mkt-008',
        name: 'Moonlit Wellness',
        address: 'Tunalı Hilmi 81',
        city: 'Ankara',
        latitude: 39.9099,
        longitude: 32.8597,
        earnRate: 1.6,
        openingHours: '09:00 - 21:00',
        phoneNumber: '+90 312 555 0108',
      ),
      const Merchant(
        id: 'mkt-009',
        name: 'Harbor Electronics',
        address: 'Konak Pier 22',
        city: 'Izmir',
        latitude: 38.4259,
        longitude: 27.1477,
        earnRate: 1.3,
        openingHours: '10:00 - 22:00',
        phoneNumber: '+90 232 555 0109',
      ),
      const Merchant(
        id: 'mkt-010',
        name: 'Royal Travel Desk',
        address: 'Beşiktaş Marina 1',
        city: 'Istanbul',
        latitude: 41.0430,
        longitude: 29.0134,
        earnRate: 3.0,
        openingHours: '09:00 - 20:00',
        phoneNumber: '+90 212 555 0110',
      ),
      const Merchant(
        id: 'mkt-011',
        name: 'Starline Grocer',
        address: 'Mecidiyeköy Center 4',
        city: 'Istanbul',
        latitude: 41.0629,
        longitude: 28.9958,
        earnRate: 1.1,
        openingHours: '07:00 - 23:00',
        phoneNumber: '+90 212 555 0111',
      ),
      const Merchant(
        id: 'mkt-012',
        name: 'Crown Cinema',
        address: 'Forum Mersin 2',
        city: 'Mersin',
        latitude: 36.8121,
        longitude: 34.6415,
        earnRate: 2.8,
        openingHours: '11:00 - 01:00',
        phoneNumber: '+90 324 555 0112',
      ),
    ]..shuffle(Random(7));
  }
}
