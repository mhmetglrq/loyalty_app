import 'package:flutter/foundation.dart';

import 'points_account.dart';

@immutable
class User {
  User({
    required this.id,
    required this.displayName,
    required this.email,
    required this.phoneNumber,
    required this.pointsAccount,
    required this.createdAt,
    this.photoPath,
    this.languageCode = 'en',
    this.notificationsEnabled = true,
    this.darkModeEnabled = true,
    List<String> linkedCards = const <String>[],
    List<String> linkedAccounts = const <String>[],
  }) : linkedCards = List<String>.unmodifiable(linkedCards),
       linkedAccounts = List<String>.unmodifiable(linkedAccounts);

  final String id;
  final String displayName;
  final String email;
  final String phoneNumber;
  final String? photoPath;
  final PointsAccount pointsAccount;
  final String languageCode;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final List<String> linkedCards;
  final List<String> linkedAccounts;
  final DateTime createdAt;

  String get primaryIdentifier => phoneNumber.isNotEmpty ? phoneNumber : email;

  bool get hasPhotoPath => photoPath != null && photoPath!.isNotEmpty;

  LoyaltyTier get tier => pointsAccount.tier;

  int get balance => pointsAccount.balance;

  User copyWith({
    String? id,
    String? displayName,
    String? email,
    String? phoneNumber,
    String? photoPath,
    bool clearPhotoPath = false,
    PointsAccount? pointsAccount,
    String? languageCode,
    bool? notificationsEnabled,
    bool? darkModeEnabled,
    List<String>? linkedCards,
    List<String>? linkedAccounts,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoPath: clearPhotoPath ? null : photoPath ?? this.photoPath,
      pointsAccount: pointsAccount ?? this.pointsAccount,
      languageCode: languageCode ?? this.languageCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      linkedCards: linkedCards ?? this.linkedCards,
      linkedAccounts: linkedAccounts ?? this.linkedAccounts,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'displayName': displayName,
    'email': email,
    'phoneNumber': phoneNumber,
    'photoPath': photoPath,
    'pointsAccount': pointsAccount.toJson(),
    'languageCode': languageCode,
    'notificationsEnabled': notificationsEnabled,
    'darkModeEnabled': darkModeEnabled,
    'linkedCards': linkedCards,
    'linkedAccounts': linkedAccounts,
    'createdAt': createdAt.toIso8601String(),
  };

  factory User.fromJson(Map<String, Object?> json) {
    return User(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      photoPath: json['photoPath'] as String?,
      pointsAccount: PointsAccount.fromJson(
        Map<String, Object?>.from(
          json['pointsAccount'] as Map? ?? const <String, Object?>{},
        ),
      ),
      languageCode: json['languageCode'] as String? ?? 'en',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      darkModeEnabled: json['darkModeEnabled'] as bool? ?? true,
      linkedCards: _readStringList(json['linkedCards']),
      linkedAccounts: _readStringList(json['linkedAccounts']),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is User &&
        other.id == id &&
        other.displayName == displayName &&
        other.email == email &&
        other.phoneNumber == phoneNumber &&
        other.photoPath == photoPath &&
        other.pointsAccount == pointsAccount &&
        other.languageCode == languageCode &&
        other.notificationsEnabled == notificationsEnabled &&
        other.darkModeEnabled == darkModeEnabled &&
        listEquals(other.linkedCards, linkedCards) &&
        listEquals(other.linkedAccounts, linkedAccounts) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    email,
    phoneNumber,
    photoPath,
    pointsAccount,
    languageCode,
    notificationsEnabled,
    darkModeEnabled,
    Object.hashAll(linkedCards),
    Object.hashAll(linkedAccounts),
    createdAt,
  );

  static List<String> _readStringList(Object? value) {
    if (value is! List) {
      return const <String>[];
    }

    return value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}
