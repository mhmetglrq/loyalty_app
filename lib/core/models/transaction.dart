import 'package:flutter/foundation.dart';

enum TransactionType { earn, spend, adjustment }

@immutable
class Transaction {
  const Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.points,
    required this.description,
    required this.createdAt,
    this.merchantName,
    this.rewardId,
    this.referenceCode,
    this.balanceAfter,
  });

  final String id;
  final String userId;
  final TransactionType type;
  final int points;
  final String description;
  final DateTime createdAt;
  final String? merchantName;
  final String? rewardId;
  final String? referenceCode;
  final int? balanceAfter;

  bool get isIncome => type == TransactionType.earn;

  Transaction copyWith({
    String? id,
    String? userId,
    TransactionType? type,
    int? points,
    String? description,
    DateTime? createdAt,
    String? merchantName,
    bool clearMerchantName = false,
    String? rewardId,
    bool clearRewardId = false,
    String? referenceCode,
    bool clearReferenceCode = false,
    int? balanceAfter,
    bool clearBalanceAfter = false,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      points: points ?? this.points,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      merchantName: clearMerchantName
          ? null
          : merchantName ?? this.merchantName,
      rewardId: clearRewardId ? null : rewardId ?? this.rewardId,
      referenceCode: clearReferenceCode
          ? null
          : referenceCode ?? this.referenceCode,
      balanceAfter: clearBalanceAfter
          ? null
          : balanceAfter ?? this.balanceAfter,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'userId': userId,
    'type': type.name,
    'points': points,
    'description': description,
    'merchantName': merchantName,
    'rewardId': rewardId,
    'referenceCode': referenceCode,
    'balanceAfter': balanceAfter,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Transaction.fromJson(Map<String, Object?> json) {
    return Transaction(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      type: TransactionType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => TransactionType.adjustment,
      ),
      points: (json['points'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      merchantName: json['merchantName'] as String?,
      rewardId: json['rewardId'] as String?,
      referenceCode: json['referenceCode'] as String?,
      balanceAfter: (json['balanceAfter'] as num?)?.toInt(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
