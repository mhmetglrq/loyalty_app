import 'package:flutter/foundation.dart';

@immutable
class UserCampaignProgress {
  const UserCampaignProgress({
    required this.userId,
    required this.campaignId,
    required this.pointsEarned,
    required this.pointsNeeded,
    required this.updatedAt,
    this.isUnlocked = false,
  });

  final String userId;
  final String campaignId;
  final int pointsEarned;
  final int pointsNeeded;
  final bool isUnlocked;
  final DateTime updatedAt;

  double get progress => pointsNeeded == 0
      ? 0
      : (pointsEarned / pointsNeeded).clamp(0.0, 1.0).toDouble();

  int get pointsRemaining => (pointsNeeded - pointsEarned).clamp(0, 1 << 31);

  String get statusLabel {
    if (isUnlocked) {
      return 'Unlocked';
    }
    if (pointsRemaining == 0) {
      return 'Ready to unlock';
    }
    return '$pointsRemaining more points needed';
  }

  UserCampaignProgress copyWith({
    String? userId,
    String? campaignId,
    int? pointsEarned,
    int? pointsNeeded,
    bool? isUnlocked,
    DateTime? updatedAt,
  }) {
    return UserCampaignProgress(
      userId: userId ?? this.userId,
      campaignId: campaignId ?? this.campaignId,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      pointsNeeded: pointsNeeded ?? this.pointsNeeded,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'userId': userId,
    'campaignId': campaignId,
    'pointsEarned': pointsEarned,
    'pointsNeeded': pointsNeeded,
    'isUnlocked': isUnlocked,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserCampaignProgress.fromJson(Map<String, Object?> json) {
    return UserCampaignProgress(
      userId: json['userId'] as String? ?? '',
      campaignId: json['campaignId'] as String? ?? '',
      pointsEarned: (json['pointsEarned'] as num?)?.toInt() ?? 0,
      pointsNeeded: (json['pointsNeeded'] as num?)?.toInt() ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
