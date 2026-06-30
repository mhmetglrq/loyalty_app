import 'package:flutter/foundation.dart';

enum AuthChannel { email, phone }

@immutable
class User {
  User({
    required this.id,
    required this.displayName,
    required this.identifier,
    required this.channel,
    required this.createdAt,
    this.photoPath,
    this.profileComplete = false,
    this.languageCode = 'en',
    this.notificationsEnabled = true,
    this.darkModeEnabled = true,
    List<String> linkedCards = const <String>[],
    List<String> linkedAccounts = const <String>[],
  }) : linkedCards = List<String>.unmodifiable(linkedCards),
       linkedAccounts = List<String>.unmodifiable(linkedAccounts);

  final String id;
  final String displayName;
  final String identifier;
  final AuthChannel channel;
  final DateTime createdAt;
  final String? photoPath;
  final bool profileComplete;
  final String languageCode;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final List<String> linkedCards;
  final List<String> linkedAccounts;

  bool get hasPhotoPath => photoPath != null && photoPath!.isNotEmpty;

  String get primaryIdentifier => identifier;

  User copyWith({
    String? id,
    String? displayName,
    String? identifier,
    AuthChannel? channel,
    DateTime? createdAt,
    String? photoPath,
    bool clearPhotoPath = false,
    bool? profileComplete,
    String? languageCode,
    bool? notificationsEnabled,
    bool? darkModeEnabled,
    List<String>? linkedCards,
    List<String>? linkedAccounts,
  }) {
    return User(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      identifier: identifier ?? this.identifier,
      channel: channel ?? this.channel,
      createdAt: createdAt ?? this.createdAt,
      photoPath: clearPhotoPath ? null : photoPath ?? this.photoPath,
      profileComplete: profileComplete ?? this.profileComplete,
      languageCode: languageCode ?? this.languageCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      linkedCards: linkedCards ?? this.linkedCards,
      linkedAccounts: linkedAccounts ?? this.linkedAccounts,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'displayName': displayName,
    'identifier': identifier,
    'channel': channel.name,
    'createdAt': createdAt.toIso8601String(),
    'photoPath': photoPath,
    'profileComplete': profileComplete,
    'languageCode': languageCode,
    'notificationsEnabled': notificationsEnabled,
    'darkModeEnabled': darkModeEnabled,
    'linkedCards': linkedCards,
    'linkedAccounts': linkedAccounts,
  };

  factory User.fromJson(Map<String, Object?> json) {
    return User(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      identifier: json['identifier'] as String? ?? '',
      channel: _readChannel(json['channel']),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      photoPath: json['photoPath'] as String?,
      profileComplete: json['profileComplete'] as bool? ?? false,
      languageCode: json['languageCode'] as String? ?? 'en',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      darkModeEnabled: json['darkModeEnabled'] as bool? ?? true,
      linkedCards: _readStringList(json['linkedCards']),
      linkedAccounts: _readStringList(json['linkedAccounts']),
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
        other.identifier == identifier &&
        other.channel == channel &&
        other.createdAt == createdAt &&
        other.photoPath == photoPath &&
        other.profileComplete == profileComplete &&
        other.languageCode == languageCode &&
        other.notificationsEnabled == notificationsEnabled &&
        other.darkModeEnabled == darkModeEnabled &&
        listEquals(other.linkedCards, linkedCards) &&
        listEquals(other.linkedAccounts, linkedAccounts);
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    identifier,
    channel,
    createdAt,
    photoPath,
    profileComplete,
    languageCode,
    notificationsEnabled,
    darkModeEnabled,
    Object.hashAll(linkedCards),
    Object.hashAll(linkedAccounts),
  );

  static AuthChannel _readChannel(Object? value) {
    final channelName = value?.toString().toLowerCase();
    return switch (channelName) {
      'phone' => AuthChannel.phone,
      _ => AuthChannel.email,
    };
  }

  static List<String> _readStringList(Object? value) {
    if (value is! List) {
      return const <String>[];
    }

    return value
        .whereType<String>()
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList(growable: false);
  }
}
