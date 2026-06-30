import 'package:flutter/foundation.dart';

import 'package:loyalty_app/core/models/points_account.dart';

@immutable
class TierModel {
  const TierModel({
    required this.balance,
    required this.currentTier,
    required this.updatedAt,
  });

  final int balance;
  final LoyaltyTier currentTier;
  final DateTime updatedAt;

  LoyaltyTier get nextTier => switch (currentTier) {
    LoyaltyTier.bronze => LoyaltyTier.silver,
    LoyaltyTier.silver => LoyaltyTier.gold,
    LoyaltyTier.gold => LoyaltyTier.platinum,
    LoyaltyTier.platinum => LoyaltyTier.platinum,
  };

  int get pointsToNextTier => switch (currentTier) {
    LoyaltyTier.bronze => (500 - balance).clamp(0, 1 << 31).toInt(),
    LoyaltyTier.silver => (2000 - balance).clamp(0, 1 << 31).toInt(),
    LoyaltyTier.gold => (5000 - balance).clamp(0, 1 << 31).toInt(),
    LoyaltyTier.platinum => 0,
  };

  double get progress => switch (currentTier) {
    LoyaltyTier.bronze => (balance / 500).clamp(0.0, 1.0),
    LoyaltyTier.silver => ((balance - 500) / 1500).clamp(0.0, 1.0),
    LoyaltyTier.gold => ((balance - 2000) / 3000).clamp(0.0, 1.0),
    LoyaltyTier.platinum => 1.0,
  };

  TierModel copyWith({
    int? balance,
    LoyaltyTier? currentTier,
    DateTime? updatedAt,
  }) {
    return TierModel(
      balance: balance ?? this.balance,
      currentTier: currentTier ?? this.currentTier,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static TierModel sample() {
    return TierModel(
      balance: 3240,
      currentTier: LoyaltyTier.gold,
      updatedAt: DateTime.now(),
    );
  }
}
