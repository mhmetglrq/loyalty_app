import 'package:flutter/foundation.dart';

enum LoyaltyTier { bronze, silver, gold, platinum }

@immutable
class PointsAccount {
  const PointsAccount({
    required this.userId,
    required this.balance,
    required this.lifetimeEarned,
    required this.lifetimeRedeemed,
    required this.tier,
    required this.updatedAt,
  });

  final String userId;
  final int balance;
  final int lifetimeEarned;
  final int lifetimeRedeemed;
  final LoyaltyTier tier;
  final DateTime updatedAt;

  int get pointsToNextTier {
    final nextThreshold = switch (tier) {
      LoyaltyTier.bronze => 500,
      LoyaltyTier.silver => 2000,
      LoyaltyTier.gold => 5000,
      LoyaltyTier.platinum => 5000,
    };
    return (nextThreshold - balance).clamp(0, 1 << 31).toInt();
  }

  bool get isMaxTier => tier == LoyaltyTier.platinum;

  PointsAccount copyWith({
    String? userId,
    int? balance,
    int? lifetimeEarned,
    int? lifetimeRedeemed,
    LoyaltyTier? tier,
    DateTime? updatedAt,
  }) {
    return PointsAccount(
      userId: userId ?? this.userId,
      balance: balance ?? this.balance,
      lifetimeEarned: lifetimeEarned ?? this.lifetimeEarned,
      lifetimeRedeemed: lifetimeRedeemed ?? this.lifetimeRedeemed,
      tier: tier ?? this.tier,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'userId': userId,
    'balance': balance,
    'lifetimeEarned': lifetimeEarned,
    'lifetimeRedeemed': lifetimeRedeemed,
    'tier': tier.name,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory PointsAccount.fromJson(Map<String, Object?> json) {
    return PointsAccount(
      userId: json['userId'] as String? ?? '',
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      lifetimeEarned: (json['lifetimeEarned'] as num?)?.toInt() ?? 0,
      lifetimeRedeemed: (json['lifetimeRedeemed'] as num?)?.toInt() ?? 0,
      tier: LoyaltyTier.values.firstWhere(
        (tier) => tier.name == json['tier'],
        orElse: () => LoyaltyTier.bronze,
      ),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
