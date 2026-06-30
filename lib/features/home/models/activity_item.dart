import 'package:flutter/foundation.dart';

enum ActivityKind { earn, spend, bonus, campaign, tier }

@immutable
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.pointsDelta,
    required this.createdAt,
    this.merchantName,
    this.referenceCode,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String subtitle;
  final int pointsDelta;
  final DateTime createdAt;
  final String? merchantName;
  final String? referenceCode;

  bool get isPositive => pointsDelta >= 0;

  String get signedPointsLabel =>
      pointsDelta >= 0 ? '+$pointsDelta' : '$pointsDelta';

  ActivityItem copyWith({
    String? id,
    ActivityKind? kind,
    String? title,
    String? subtitle,
    int? pointsDelta,
    DateTime? createdAt,
    String? merchantName,
    bool clearMerchantName = false,
    String? referenceCode,
    bool clearReferenceCode = false,
  }) {
    return ActivityItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      pointsDelta: pointsDelta ?? this.pointsDelta,
      createdAt: createdAt ?? this.createdAt,
      merchantName: clearMerchantName
          ? null
          : merchantName ?? this.merchantName,
      referenceCode: clearReferenceCode
          ? null
          : referenceCode ?? this.referenceCode,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'title': title,
    'subtitle': subtitle,
    'pointsDelta': pointsDelta,
    'createdAt': createdAt.toIso8601String(),
    'merchantName': merchantName,
    'referenceCode': referenceCode,
  };

  factory ActivityItem.fromJson(Map<String, Object?> json) {
    return ActivityItem(
      id: json['id'] as String? ?? '',
      kind: ActivityKind.values.firstWhere(
        (kind) => kind.name == json['kind'],
        orElse: () => ActivityKind.earn,
      ),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      pointsDelta: (json['pointsDelta'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      merchantName: json['merchantName'] as String?,
      referenceCode: json['referenceCode'] as String?,
    );
  }
}
