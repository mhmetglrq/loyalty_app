import 'package:flutter/foundation.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/campaign.dart';
import 'package:loyalty_app/core/models/points_account.dart';

import '../models/activity_item.dart';

abstract class HomeRepository {
  Future<Result<HomeDashboard>> fetchDashboard();
}

@immutable
class HomeDashboard {
  const HomeDashboard({
    required this.memberName,
    required this.pointsAccount,
    required this.campaigns,
    required this.activities,
    required this.lastSyncedAt,
  });

  final String memberName;
  final PointsAccount pointsAccount;
  final List<Campaign> campaigns;
  final List<ActivityItem> activities;
  final DateTime lastSyncedAt;

  Campaign? get activeCampaign => campaigns.isEmpty
      ? null
      : campaigns.firstWhere(
          (campaign) => !campaign.isExpired && campaign.progress < 1.0,
          orElse: () => campaigns.first,
        );

  bool get hasCampaigns => campaigns.isNotEmpty;

  bool get hasActivities => activities.isNotEmpty;

  HomeDashboard copyWith({
    String? memberName,
    PointsAccount? pointsAccount,
    List<Campaign>? campaigns,
    List<ActivityItem>? activities,
    DateTime? lastSyncedAt,
  }) {
    return HomeDashboard(
      memberName: memberName ?? this.memberName,
      pointsAccount: pointsAccount ?? this.pointsAccount,
      campaigns: List<Campaign>.unmodifiable(campaigns ?? this.campaigns),
      activities: List<ActivityItem>.unmodifiable(
        activities ?? this.activities,
      ),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'memberName': memberName,
    'pointsAccount': pointsAccount.toJson(),
    'campaigns': campaigns.map((campaign) => campaign.toJson()).toList(),
    'activities': activities.map((activity) => activity.toJson()).toList(),
    'lastSyncedAt': lastSyncedAt.toIso8601String(),
  };

  factory HomeDashboard.fromJson(Map<String, Object?> json) {
    return HomeDashboard(
      memberName: json['memberName'] as String? ?? '',
      pointsAccount: PointsAccount.fromJson(
        (json['pointsAccount'] as Map?)?.cast<String, Object?>() ??
            <String, Object?>{},
      ),
      campaigns: _readCampaigns(json['campaigns']),
      activities: _readActivities(json['activities']),
      lastSyncedAt:
          DateTime.tryParse(json['lastSyncedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static List<Campaign> _readCampaigns(Object? value) {
    if (value is! List) {
      return const <Campaign>[];
    }

    return value
        .whereType<Map>()
        .map((entry) => Campaign.fromJson(entry.cast<String, Object?>()))
        .toList(growable: false);
  }

  static List<ActivityItem> _readActivities(Object? value) {
    if (value is! List) {
      return const <ActivityItem>[];
    }

    return value
        .whereType<Map>()
        .map((entry) => ActivityItem.fromJson(entry.cast<String, Object?>()))
        .toList(growable: false);
  }
}
