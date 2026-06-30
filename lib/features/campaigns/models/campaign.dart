import 'dart:math' as math;

import 'package:flutter/foundation.dart';

@immutable
class Campaign {
  const Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.startsAt,
    required this.endsAt,
    required this.pointsGoal,
    required this.currentPoints,
    required this.imageUrl,
    this.flashOffer = false,
    this.partnerName,
    this.rewardDescription,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startsAt;
  final DateTime endsAt;
  final int pointsGoal;
  final int currentPoints;
  final String imageUrl;
  final bool flashOffer;
  final String? partnerName;
  final String? rewardDescription;

  double get progress => pointsGoal == 0
      ? 0
      : (currentPoints / pointsGoal).clamp(0.0, 1.0).toDouble();

  bool get isUpcoming => DateTime.now().isBefore(startsAt);

  bool get isExpired => DateTime.now().isAfter(endsAt);

  bool get isLive => !isUpcoming && !isExpired;

  bool get isEndingSoon =>
      isLive && remainingDuration <= const Duration(hours: 24);

  int get pointsRemaining => math.max(0, pointsGoal - currentPoints);

  Duration get remainingDuration => endsAt.difference(DateTime.now());

  String get heroTag => 'campaign-hero-$id';

  String get progressLabel => '$currentPoints / $pointsGoal';

  String get countdownLabel {
    if (isExpired) {
      return 'Expired';
    }

    final remaining = remainingDuration;
    if (remaining.inDays > 0) {
      return '${remaining.inDays}d left';
    }
    if (remaining.inHours > 0) {
      return '${remaining.inHours}h left';
    }
    if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes}m left';
    }
    return 'Ending soon';
  }

  Campaign copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startsAt,
    DateTime? endsAt,
    int? pointsGoal,
    int? currentPoints,
    String? imageUrl,
    bool? flashOffer,
    String? partnerName,
    bool clearPartnerName = false,
    String? rewardDescription,
    bool clearRewardDescription = false,
  }) {
    return Campaign(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      pointsGoal: pointsGoal ?? this.pointsGoal,
      currentPoints: currentPoints ?? this.currentPoints,
      imageUrl: imageUrl ?? this.imageUrl,
      flashOffer: flashOffer ?? this.flashOffer,
      partnerName: clearPartnerName ? null : partnerName ?? this.partnerName,
      rewardDescription: clearRewardDescription
          ? null
          : rewardDescription ?? this.rewardDescription,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'description': description,
    'startsAt': startsAt.toIso8601String(),
    'endsAt': endsAt.toIso8601String(),
    'pointsGoal': pointsGoal,
    'currentPoints': currentPoints,
    'imageUrl': imageUrl,
    'flashOffer': flashOffer,
    'partnerName': partnerName,
    'rewardDescription': rewardDescription,
  };

  factory Campaign.fromJson(Map<String, Object?> json) {
    return Campaign(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      startsAt:
          DateTime.tryParse(json['startsAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      endsAt:
          DateTime.tryParse(json['endsAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      pointsGoal: (json['pointsGoal'] as num?)?.toInt() ?? 0,
      currentPoints: (json['currentPoints'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
      flashOffer: json['flashOffer'] as bool? ?? false,
      partnerName: json['partnerName'] as String?,
      rewardDescription: json['rewardDescription'] as String?,
    );
  }
}
