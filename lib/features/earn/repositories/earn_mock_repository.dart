import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/utils/latency_simulator.dart';

import '../models/earn_result.dart';
import 'earn_repository.dart';

class MockEarnRepository implements EarnRepository {
  MockEarnRepository({
    Random? random,
    DateTime Function()? now,
    this.minLatency = const Duration(milliseconds: 220),
    this.maxLatency = const Duration(milliseconds: 500),
    this.networkFailureRate = 0,
    int initialBalance = 3240,
  }) : _random = random ?? Random(),
       _now = now ?? DateTime.now,
       _simulator = LatencySimulator(
         random: random ?? Random(),
         minLatency: minLatency,
         maxLatency: maxLatency,
         failureRate: networkFailureRate,
       ),
       _currentBalance = initialBalance {
    _seedMerchants();
  }

  final Random _random;
  final DateTime Function() _now;
  final LatencySimulator _simulator;
  final Duration minLatency;
  final Duration maxLatency;
  final double networkFailureRate;

  int _currentBalance;
  final Map<String, EarnMerchant> _merchantsByCode = <String, EarnMerchant>{};

  @override
  int get currentBalance => _currentBalance;

  @override
  List<EarnMerchant> get cachedMerchants =>
      List<EarnMerchant>.unmodifiable(_merchantsByCode.values.toList());

  @override
  Future<Result<List<EarnMerchant>>> fetchFeaturedMerchants() async {
    return _simulator.run(() => cachedMerchants);
  }

  @override
  Future<Result<EarnMerchant>> previewMerchantCode(String merchantCode) async {
    final normalized = _normalizeCode(merchantCode);
    if (normalized.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Enter a merchant code to continue.'),
      );
    }

    final result = await _simulator.run(() => _merchantsByCode[normalized]);
    return switch (result) {
      Ok<EarnMerchant?>(value: final merchant?) => Ok(
        merchant.copyWith(
          balanceAfter: _currentBalance + merchant.pointsPreview,
          updatedAt: _now(),
        ),
      ),
      Ok<EarnMerchant?>(value: null) => const Err(
        NotFoundFailure(message: 'Merchant code not recognized.'),
      ),
      Err<EarnMerchant?>(failure: final failure) => Err(failure),
    };
  }

  @override
  Future<Result<EarnResult>> confirmEarn({
    required EarnMerchant merchant,
    required EarnScanSource source,
  }) async {
    return _simulator.run(() {
      final before = _currentBalance;
      final after = before + merchant.pointsPreview;
      _currentBalance = after;

      final confirmedMerchant = merchant.copyWith(
        balanceAfter: after,
        updatedAt: _now(),
      );
      _merchantsByCode[_normalizeCode(merchant.code)] = confirmedMerchant;

      if (kDebugMode) {
        debugPrint(
          'MockEarnRepository confirmed ${merchant.displayCode}: '
          '${merchant.pointsPreview} points (${source.name})',
        );
      }

      return EarnResult(
        id: 'earn_${_now().microsecondsSinceEpoch}',
        merchantId: merchant.id,
        merchantName: merchant.name,
        merchantCode: merchant.displayCode,
        pointsEarned: merchant.pointsPreview,
        balanceBefore: before,
        balanceAfter: after,
        createdAt: _now(),
        referenceCode: 'QR-${_random.nextInt(9000) + 1000}',
        source: source,
        earnRate: merchant.earnRate,
      );
    });
  }

  void _seedMerchants() {
    final now = _now();
    final merchants = <EarnMerchant>[
      EarnMerchant(
        id: 'm_01',
        code: 'VMART-1024',
        name: 'Silver Spoon Bistro',
        category: EarnMerchantCategory.dining,
        pointsPreview: 180,
        balanceAfter: _currentBalance + 180,
        earnRate: 'x2 lunch',
        updatedAt: now,
        tagline: 'Daily dining bonus',
        locationLabel: 'Istanbul, TR',
        openHours: '08:00 - 22:00',
      ),
      EarnMerchant(
        id: 'm_02',
        code: 'COFFEE-2048',
        name: 'Night Roast Coffee',
        category: EarnMerchantCategory.dining,
        pointsPreview: 95,
        balanceAfter: _currentBalance + 95,
        earnRate: 'x1.5 drinks',
        updatedAt: now,
        tagline: 'Limited-time brew streak',
        locationLabel: 'Karakoy',
        openHours: '07:00 - 21:00',
      ),
      EarnMerchant(
        id: 'm_03',
        code: 'FUEL-7788',
        name: 'Pulse Fuel',
        category: EarnMerchantCategory.fuel,
        pointsPreview: 140,
        balanceAfter: _currentBalance + 140,
        earnRate: '1 pt / 3 TL',
        updatedAt: now,
        tagline: 'Weekend refuel bonus',
        locationLabel: 'Levent',
        openHours: '24/7',
      ),
      EarnMerchant(
        id: 'm_04',
        code: 'MALL-3311',
        name: 'Golden Arcade',
        category: EarnMerchantCategory.retail,
        pointsPreview: 250,
        balanceAfter: _currentBalance + 250,
        earnRate: 'VIP partner',
        updatedAt: now,
        tagline: 'Retail spend accelerator',
        locationLabel: 'City Mall',
        openHours: '10:00 - 23:00',
      ),
      EarnMerchant(
        id: 'm_05',
        code: 'TRVL-8899',
        name: 'Skyline Travel',
        category: EarnMerchantCategory.travel,
        pointsPreview: 320,
        balanceAfter: _currentBalance + 320,
        earnRate: 'x3 booking',
        updatedAt: now,
        tagline: 'Travel tier booster',
        locationLabel: 'Online',
        openHours: 'Always open',
      ),
    ];

    for (final merchant in merchants) {
      _merchantsByCode[_normalizeCode(merchant.code)] = merchant;
    }
  }

  String _normalizeCode(String value) {
    return value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  }
}

class EarnRepositoryImpl extends MockEarnRepository {
  EarnRepositoryImpl({
    super.random,
    super.now,
    super.minLatency,
    super.maxLatency,
    super.networkFailureRate,
    super.initialBalance,
  });
}
