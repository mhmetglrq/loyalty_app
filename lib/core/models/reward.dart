import 'package:flutter/foundation.dart';

enum RewardCategory { gift, discount, voucher, experience }

@immutable
class Reward {
  const Reward({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.pointsCost,
    required this.imageUrl,
    required this.active,
    required this.createdAt,
    this.stock,
    this.expiresAt,
    this.partnerName,
  });

  final String id;
  final String title;
  final String description;
  final RewardCategory category;
  final int pointsCost;
  final String imageUrl;
  final bool active;
  final DateTime createdAt;
  final int? stock;
  final DateTime? expiresAt;
  final String? partnerName;

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  Reward copyWith({
    String? id,
    String? title,
    String? description,
    RewardCategory? category,
    int? pointsCost,
    String? imageUrl,
    bool? active,
    DateTime? createdAt,
    int? stock,
    bool clearStock = false,
    DateTime? expiresAt,
    bool clearExpiresAt = false,
    String? partnerName,
    bool clearPartnerName = false,
  }) {
    return Reward(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      pointsCost: pointsCost ?? this.pointsCost,
      imageUrl: imageUrl ?? this.imageUrl,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      stock: clearStock ? null : stock ?? this.stock,
      expiresAt: clearExpiresAt ? null : expiresAt ?? this.expiresAt,
      partnerName: clearPartnerName ? null : partnerName ?? this.partnerName,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'pointsCost': pointsCost,
    'imageUrl': imageUrl,
    'active': active,
    'createdAt': createdAt.toIso8601String(),
    'stock': stock,
    'expiresAt': expiresAt?.toIso8601String(),
    'partnerName': partnerName,
  };

  factory Reward.fromJson(Map<String, Object?> json) {
    return Reward(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: RewardCategory.values.firstWhere(
        (category) => category.name == json['category'],
        orElse: () => RewardCategory.voucher,
      ),
      pointsCost: (json['pointsCost'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
      active: json['active'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      stock: (json['stock'] as num?)?.toInt(),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      partnerName: json['partnerName'] as String?,
    );
  }
}
