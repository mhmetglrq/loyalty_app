import 'package:flutter/foundation.dart';

enum RedeemedRewardStatus { active, used, expired }

@immutable
class RedeemedReward {
  const RedeemedReward({
    required this.id,
    required this.rewardId,
    required this.title,
    required this.redeemedAt,
    required this.expiresAt,
    required this.status,
    required this.redemptionCode,
    this.partnerName,
    this.notes,
  });

  final String id;
  final String rewardId;
  final String title;
  final DateTime redeemedAt;
  final DateTime expiresAt;
  final RedeemedRewardStatus status;
  final String redemptionCode;
  final String? partnerName;
  final String? notes;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  RedeemedReward copyWith({
    String? id,
    String? rewardId,
    String? title,
    DateTime? redeemedAt,
    DateTime? expiresAt,
    RedeemedRewardStatus? status,
    String? redemptionCode,
    String? partnerName,
    bool clearPartnerName = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return RedeemedReward(
      id: id ?? this.id,
      rewardId: rewardId ?? this.rewardId,
      title: title ?? this.title,
      redeemedAt: redeemedAt ?? this.redeemedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      redemptionCode: redemptionCode ?? this.redemptionCode,
      partnerName: clearPartnerName ? null : partnerName ?? this.partnerName,
      notes: clearNotes ? null : notes ?? this.notes,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'rewardId': rewardId,
    'title': title,
    'redeemedAt': redeemedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'status': status.name,
    'redemptionCode': redemptionCode,
    'partnerName': partnerName,
    'notes': notes,
  };

  factory RedeemedReward.fromJson(Map<String, Object?> json) {
    return RedeemedReward(
      id: json['id'] as String? ?? '',
      rewardId: json['rewardId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      redeemedAt:
          DateTime.tryParse(json['redeemedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      expiresAt:
          DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: RedeemedRewardStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => RedeemedRewardStatus.active,
      ),
      redemptionCode: json['redemptionCode'] as String? ?? '',
      partnerName: json['partnerName'] as String?,
      notes: json['notes'] as String?,
    );
  }
}
