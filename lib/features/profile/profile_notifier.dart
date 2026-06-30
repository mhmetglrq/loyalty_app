import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/points_account.dart';
import 'package:loyalty_app/core/models/user.dart';
import 'package:loyalty_app/core/providers/locale_provider.dart';
import 'package:loyalty_app/core/providers/theme_mode_provider.dart';
import 'package:loyalty_app/core/services/secure_storage_service.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';

const String _profileStorageKey = 'profile_state_v1';

enum ProfileSurfaceTab { overview, preferences, security }

final profileSurfaceTabProvider =
    StateNotifierProvider<ProfileSurfaceTabNotifier, ProfileSurfaceTab>(
      (ref) => ProfileSurfaceTabNotifier(),
    );

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileState>(ProfileNotifier.new);

class ProfileSurfaceTabNotifier extends StateNotifier<ProfileSurfaceTab> {
  ProfileSurfaceTabNotifier() : super(ProfileSurfaceTab.overview);

  void select(ProfileSurfaceTab tab) {
    state = tab;
  }

  void showOverview() => select(ProfileSurfaceTab.overview);

  void showPreferences() => select(ProfileSurfaceTab.preferences);

  void showSecurity() => select(ProfileSurfaceTab.security);
}

class ProfileState {
  const ProfileState({
    required this.user,
    this.isBusy = false,
    this.errorMessage = '',
    this.lastSavedAt,
    this.isSignedOut = false,
  });

  final User user;
  final bool isBusy;
  final String errorMessage;
  final DateTime? lastSavedAt;
  final bool isSignedOut;

  bool get hasError => errorMessage.trim().isNotEmpty;

  bool get notificationsEnabled => user.notificationsEnabled;

  bool get darkModeEnabled => user.darkModeEnabled;

  String get languageCode => user.languageCode;

  int get linkedCardCount => user.linkedCards.length;

  int get linkedAccountCount => user.linkedAccounts.length;

  ProfileState copyWith({
    User? user,
    bool? isBusy,
    String? errorMessage,
    bool clearErrorMessage = false,
    DateTime? lastSavedAt,
    bool clearLastSavedAt = false,
    bool? isSignedOut,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearErrorMessage ? '' : errorMessage ?? this.errorMessage,
      lastSavedAt: clearLastSavedAt ? null : lastSavedAt ?? this.lastSavedAt,
      isSignedOut: isSignedOut ?? this.isSignedOut,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'user': user.toJson(),
    'isBusy': isBusy,
    'errorMessage': errorMessage,
    'lastSavedAt': lastSavedAt?.toIso8601String(),
    'isSignedOut': isSignedOut,
  };

  factory ProfileState.fromJson(Map<String, Object?> json) {
    final userJson = Map<String, Object?>.from(
      json['user'] as Map? ?? const <String, Object?>{},
    );

    return ProfileState(
      user: User.fromJson(userJson),
      isBusy: json['isBusy'] as bool? ?? false,
      errorMessage: json['errorMessage'] as String? ?? '',
      isSignedOut: json['isSignedOut'] as bool? ?? false,
      lastSavedAt:
          DateTime.tryParse(json['lastSavedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  factory ProfileState.seed() {
    return ProfileState(
      user: User(
        id: 'profile_demo_user',
        displayName: 'Aylin Vault',
        email: 'aylin@loyaltyplus.app',
        phoneNumber: '+90 555 321 88 44',
        photoPath: 'ruby',
        pointsAccount: PointsAccount(
          userId: 'profile_demo_user',
          balance: 3280,
          lifetimeEarned: 4820,
          lifetimeRedeemed: 1540,
          tier: LoyaltyTier.gold,
          updatedAt: DateTime(2026, 6, 30, 9, 0),
        ),
        languageCode: 'en',
        notificationsEnabled: true,
        darkModeEnabled: true,
        linkedCards: <String>['Visa •••• 1284', 'Mastercard •••• 5032'],
        linkedAccounts: <String>['Apple Pay', 'Google Wallet'],
        createdAt: DateTime(2025, 1, 15),
      ),
      lastSavedAt: DateTime.now(),
    );
  }
}

class ProfileNotifier extends AsyncNotifier<ProfileState> {
  SecureStorageService get _storage => SecureStorageService.instance;

  @override
  Future<ProfileState> build() async {
    final stateFromStorage = await _readStoredState();
    _syncAppSettings(stateFromStorage.user);
    return stateFromStorage;
  }

  Future<void> refresh() async {
    state = const AsyncLoading<ProfileState>();
    state = AsyncData(await _readStoredState());
  }

  Future<void> updateDisplayName(String value) async {
    final current = _currentState;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      state = AsyncData(
        current.copyWith(errorMessage: 'Enter a display name.'),
      );
      return;
    }

    await _save(
      current.copyWith(
        user: current.user.copyWith(displayName: trimmed),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> updatePhotoPath(String? value) async {
    final current = _currentState;
    await _save(
      current.copyWith(
        user: current.user.copyWith(
          photoPath: value,
          clearPhotoPath: value == null,
        ),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> clearPhotoPath() async {
    final current = _currentState;
    await _save(
      current.copyWith(
        user: current.user.copyWith(clearPhotoPath: true),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final current = _currentState;
    await _save(
      current.copyWith(
        user: current.user.copyWith(notificationsEnabled: enabled),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> toggleNotifications() async {
    await setNotificationsEnabled(!_currentState.notificationsEnabled);
  }

  Future<void> setLanguageCode(String languageCode) async {
    final current = _currentState;
    final normalized = languageCode.toLowerCase() == 'tr' ? 'tr' : 'en';
    await _save(
      current.copyWith(
        user: current.user.copyWith(languageCode: normalized),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
    ref.read(localeProvider.notifier).setLocale(Locale(normalized));
  }

  Future<void> toggleLanguage() async {
    await setLanguageCode(_currentState.languageCode == 'tr' ? 'en' : 'tr');
  }

  Future<void> setDarkModeEnabled(bool enabled) async {
    final current = _currentState;
    await _save(
      current.copyWith(
        user: current.user.copyWith(darkModeEnabled: enabled),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
    final themeNotifier = ref.read(themeModeProvider.notifier);
    if (enabled) {
      themeNotifier.setDark();
    } else {
      themeNotifier.setLight();
    }
  }

  Future<void> toggleThemeMode() async {
    await setDarkModeEnabled(!_currentState.darkModeEnabled);
  }

  Future<void> addLinkedCard(String card) async {
    final current = _currentState;
    final trimmed = card.trim();
    if (trimmed.isEmpty) {
      state = AsyncData(current.copyWith(errorMessage: 'Enter a card label.'));
      return;
    }

    final nextCards = <String>{
      ...current.user.linkedCards,
      trimmed,
    }.toList(growable: false);

    await _save(
      current.copyWith(
        user: current.user.copyWith(linkedCards: nextCards),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeLinkedCard(String card) async {
    final current = _currentState;
    final nextCards = current.user.linkedCards
        .where((item) => item != card)
        .toList(growable: false);
    await _save(
      current.copyWith(
        user: current.user.copyWith(linkedCards: nextCards),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> addLinkedAccount(String account) async {
    final current = _currentState;
    final trimmed = account.trim();
    if (trimmed.isEmpty) {
      state = AsyncData(
        current.copyWith(errorMessage: 'Enter an account label.'),
      );
      return;
    }

    final nextAccounts = <String>{
      ...current.user.linkedAccounts,
      trimmed,
    }.toList(growable: false);

    await _save(
      current.copyWith(
        user: current.user.copyWith(linkedAccounts: nextAccounts),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeLinkedAccount(String account) async {
    final current = _currentState;
    final nextAccounts = current.user.linkedAccounts
        .where((item) => item != account)
        .toList(growable: false);
    await _save(
      current.copyWith(
        user: current.user.copyWith(linkedAccounts: nextAccounts),
        clearErrorMessage: true,
        lastSavedAt: DateTime.now(),
      ),
    );
  }

  Future<bool> signOut() async {
    final current = _currentState;
    state = AsyncData(current.copyWith(isBusy: true, clearErrorMessage: true));

    final result = await ref.read(authRepositoryProvider).signOut();
    if (result is Err<bool>) {
      state = AsyncData(
        current.copyWith(isBusy: false, errorMessage: result.failure.message),
      );
      return false;
    }

    await _storage.delete(key: _profileStorageKey);
    state = AsyncData(
      current.copyWith(
        isBusy: false,
        clearErrorMessage: true,
        isSignedOut: true,
      ),
    );
    return true;
  }

  ProfileState get _currentState => state.valueOrNull ?? ProfileState.seed();

  Future<ProfileState> _readStoredState() async {
    try {
      final raw = await _storage.read(key: _profileStorageKey);
      if (raw == null || raw.isEmpty) {
        final seed = ProfileState.seed();
        await _persist(seed);
        return seed;
      }

      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final state = ProfileState.fromJson(decoded.cast<String, Object?>());
        return state;
      }
    } catch (_) {
      // Fall back to seed state when the cache is malformed.
    }

    final fallback = ProfileState.seed();
    await _persist(fallback);
    return fallback;
  }

  Future<void> _save(ProfileState next) async {
    await _persist(next);
    _syncAppSettings(next.user);
    state = AsyncData(next);
  }

  Future<void> _persist(ProfileState next) async {
    await _storage.write(
      key: _profileStorageKey,
      value: jsonEncode(next.toJson()),
    );
  }

  void _syncAppSettings(User user) {
    ref.read(localeProvider.notifier).setLocale(Locale(user.languageCode));
    final themeNotifier = ref.read(themeModeProvider.notifier);
    if (user.darkModeEnabled) {
      themeNotifier.setDark();
    } else {
      themeNotifier.setLight();
    }
  }
}
