import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/services/secure_storage_service.dart';
import 'package:loyalty_app/core/utils/latency_simulator.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    Random? random,
    DateTime Function()? now,
    LatencySimulator? latencySimulator,
    SecureStorageService? storage,
    this.minLatency = const Duration(milliseconds: 200),
    this.maxLatency = const Duration(milliseconds: 500),
    this.networkFailureRate = 0,
  }) : _random = random ?? Random(),
       _now = now ?? DateTime.now,
       _storage = storage ?? SecureStorageService.instance,
       _latency =
           latencySimulator ??
           LatencySimulator(
             random: random,
             minLatency: minLatency,
             maxLatency: maxLatency,
             failureRate: networkFailureRate,
           ) {
    if (maxLatency < minLatency) {
      throw ArgumentError.value(
        maxLatency,
        'maxLatency',
        'Must be greater than or equal to minLatency.',
      );
    }
    if (networkFailureRate < 0 || networkFailureRate > 1) {
      throw ArgumentError.value(
        networkFailureRate,
        'networkFailureRate',
        'Must be between 0 and 1.',
      );
    }

    _seedDemoUsers();
  }

  static const Duration _otpValidity = Duration(minutes: 5);
  static const Duration _lockoutDuration = Duration(minutes: 5);
  static const int _maxAttempts = 3;
  static const String _sessionStorageKey = 'mock_auth_session';

  final Random _random;
  final DateTime Function() _now;
  final SecureStorageService _storage;
  final LatencySimulator _latency;
  final Duration minLatency;
  final Duration maxLatency;
  final double networkFailureRate;

  final Map<String, AuthUser> _users = <String, AuthUser>{};
  final Map<String, _ChallengeRecord> _challenges =
      <String, _ChallengeRecord>{};

  AuthSession? _session;

  @override
  Future<Result<AuthSession?>> restoreSession() {
    return _latency.run<AuthSession?>(() async {
      final rawSession = await _storage.read(key: _sessionStorageKey);
      if (rawSession != null && rawSession.isNotEmpty) {
        final decoded = jsonDecode(rawSession);
        if (decoded is Map) {
          final session = _decodeSession(decoded.cast<String, Object?>());
          if (session != null) {
            _session = session;
            _users[_canonicalKey(
                  session.user.identifier,
                  session.user.channel,
                )] =
                session.user;
            return session;
          }
        }
      }

      return _session;
    });
  }

  @override
  Future<Result<AuthChallenge>> requestOtp({
    required AuthChannel channel,
    required String identifier,
  }) {
    return _latency.run<AuthChallenge>(() async {
      final trimmedIdentifier = identifier.trim();
      if (!_isValidIdentifier(trimmedIdentifier, channel)) {
        throw const ValidationFailure(
          message: 'Enter a valid email or phone number.',
        );
      }

      final key = _canonicalKey(trimmedIdentifier, channel);
      final user = _users.putIfAbsent(
        key,
        () => AuthUser(
          id: _createId('user'),
          displayName: _suggestDisplayName(trimmedIdentifier),
          identifier: trimmedIdentifier,
          channel: channel,
          profileComplete: false,
          createdAt: _now(),
        ),
      );

      _removeChallengesForKey(key);

      final challengeId = _createId('otp');
      final code = _generateCode();
      final expiresAt = _now().add(_otpValidity);

      _challenges[challengeId] = _ChallengeRecord(
        id: challengeId,
        userKey: key,
        code: code,
        channel: channel,
        expiresAt: expiresAt,
        attemptsRemaining: _maxAttempts,
      );

      if (kDebugMode) {
        debugPrint('MockAuthRepository OTP for $key: $code (${channel.name})');
      }

      return AuthChallenge(
        id: challengeId,
        identifier: user.identifier,
        channel: channel,
        maskedDestination: _maskIdentifier(user.identifier, channel),
        code: code,
        expiresAt: expiresAt,
        attemptsRemaining: _maxAttempts,
      );
    });
  }

  @override
  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  }) {
    return _latency.run<AuthSession>(() async {
      final challenge = _challenges[challengeId];
      if (challenge == null) {
        throw const ValidationFailure(message: 'OTP request not found.');
      }

      final now = _now();
      if (challenge.isLocked(now)) {
        throw const UnauthorizedFailure(
          message: 'Too many attempts. Try again later.',
        );
      }

      if (now.isAfter(challenge.expiresAt)) {
        _challenges.remove(challengeId);
        throw const UnauthorizedFailure(
          message: 'OTP expired. Request a new code.',
        );
      }

      if (!_isValidOtp(otp)) {
        throw _rejectChallenge(challenge, now);
      }

      final user = _users[challenge.userKey];
      if (user == null) {
        throw const NotFoundFailure(message: 'User profile not found.');
      }

      if (otp.trim() != challenge.code) {
        throw _rejectChallenge(challenge, now);
      }

      final session = AuthSession(
        user: user,
        token: _createId('token'),
        issuedAt: now,
      );
      _session = session;
      _challenges.remove(challengeId);
      await _storage.write(
        key: _sessionStorageKey,
        value: jsonEncode(_encodeSession(session)),
      );
      return session;
    });
  }

  @override
  Future<Result<AuthSession>> completeProfile({
    required String displayName,
    String? photoPath,
  }) {
    return _latency.run<AuthSession>(() async {
      final currentSession = _session;
      if (currentSession == null) {
        throw const UnauthorizedFailure();
      }

      final trimmedName = displayName.trim();
      final updatedUser = currentSession.user.copyWith(
        displayName: trimmedName.isEmpty
            ? currentSession.user.displayName
            : trimmedName,
        photoPath: photoPath,
        profileComplete: true,
      );

      _users[_canonicalKey(updatedUser.identifier, updatedUser.channel)] =
          updatedUser;
      final updatedSession = currentSession.copyWith(user: updatedUser);
      _session = updatedSession;
      await _storage.write(
        key: _sessionStorageKey,
        value: jsonEncode(_encodeSession(updatedSession)),
      );
      return updatedSession;
    });
  }

  @override
  Future<Result<bool>> signOut() {
    return _latency.run<bool>(() async {
      _session = null;
      await _storage.delete(key: _sessionStorageKey);
      return true;
    });
  }

  void _seedDemoUsers() {
    _users[_canonicalKey('+905551110000', AuthChannel.phone)] = AuthUser(
      id: 'user_demo_phone',
      displayName: 'Leyla Quest',
      identifier: '+905551110000',
      channel: AuthChannel.phone,
      profileComplete: true,
      createdAt: DateTime(2025, 1, 1),
      photoPath: 'avatar-hero',
    );

    _users[_canonicalKey('hero@loyaltyplus.app', AuthChannel.email)] = AuthUser(
      id: 'user_demo_email',
      displayName: 'Mert Vault',
      identifier: 'hero@loyaltyplus.app',
      channel: AuthChannel.email,
      profileComplete: true,
      createdAt: DateTime(2025, 1, 2),
    );
  }

  AppFailure _rejectChallenge(_ChallengeRecord challenge, DateTime now) {
    challenge.attemptsRemaining -= 1;
    if (challenge.attemptsRemaining <= 0) {
      challenge.lockedUntil = now.add(_lockoutDuration);
      return const UnauthorizedFailure(
        message: 'Too many attempts. Try again later.',
      );
    }

    return ValidationFailure(
      message: 'Invalid OTP. ${challenge.attemptsRemaining} attempts left.',
    );
  }

  bool _isValidIdentifier(String identifier, AuthChannel channel) {
    if (channel == AuthChannel.email) {
      final value = identifier.trim();
      final parts = value.split('@');
      return parts.length == 2 &&
          parts.first.isNotEmpty &&
          parts.last.contains('.') &&
          !parts.last.startsWith('.');
    }

    final digits = identifier.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10;
  }

  bool _isValidOtp(String otp) => RegExp(r'^\d{6}$').hasMatch(otp.trim());

  String _canonicalKey(String value, AuthChannel channel) {
    final trimmed = value.trim();
    if (channel == AuthChannel.email) {
      return trimmed.toLowerCase();
    }
    return trimmed.replaceAll(RegExp(r'\D'), '');
  }

  String _generateCode() =>
      List<int>.generate(6, (_) => _random.nextInt(10)).join();

  String _createId(String prefix) =>
      '$prefix-${_now().microsecondsSinceEpoch}-${_random.nextInt(9999)}';

  String _suggestDisplayName(String identifier) {
    final value = identifier.trim();
    if (value.contains('@')) {
      return value
          .split('@')
          .first
          .replaceAll('.', ' ')
          .trim()
          .split(RegExp(r'\s+'))
          .where((part) => part.isNotEmpty)
          .map(_capitalize)
          .join(' ');
    }

    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) {
      return 'Member ${digits.substring(digits.length - 4)}';
    }
    return 'New Member';
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return value[0].toUpperCase() + value.substring(1);
  }

  String _maskIdentifier(String identifier, AuthChannel channel) {
    if (channel == AuthChannel.email) {
      final parts = identifier.trim().split('@');
      if (parts.length != 2 || parts.first.isEmpty) {
        return '***';
      }
      final local = parts.first;
      final visible = local.length <= 2 ? local : local.substring(0, 2);
      return '$visible***@${parts.last}';
    }

    final digits = identifier.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 2) {
      return '***$digits';
    }
    return '*** *** ${digits.substring(digits.length - 2)}';
  }

  void _removeChallengesForKey(String key) {
    final staleChallengeIds = _challenges.entries
        .where((entry) => entry.value.userKey == key)
        .map((entry) => entry.key)
        .toList(growable: false);
    for (final staleId in staleChallengeIds) {
      _challenges.remove(staleId);
    }
  }

  Map<String, Object?> _encodeSession(AuthSession session) {
    return <String, Object?>{
      'user': <String, Object?>{
        'id': session.user.id,
        'displayName': session.user.displayName,
        'identifier': session.user.identifier,
        'channel': session.user.channel.name,
        'profileComplete': session.user.profileComplete,
        'createdAt': session.user.createdAt.toIso8601String(),
        'photoPath': session.user.photoPath,
      },
      'token': session.token,
      'issuedAt': session.issuedAt.toIso8601String(),
    };
  }

  AuthSession? _decodeSession(Map<String, Object?> json) {
    final userJson = json['user'];
    if (userJson is! Map) {
      return null;
    }

    final userMap = userJson.cast<String, Object?>();
    final user = AuthUser(
      id: userMap['id'] as String? ?? '',
      displayName: userMap['displayName'] as String? ?? '',
      identifier: userMap['identifier'] as String? ?? '',
      channel: _readChannel(userMap['channel']),
      profileComplete: userMap['profileComplete'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(userMap['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      photoPath: userMap['photoPath'] as String?,
    );

    return AuthSession(
      user: user,
      token: json['token'] as String? ?? '',
      issuedAt:
          DateTime.tryParse(json['issuedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  AuthChannel _readChannel(Object? value) {
    return switch (value?.toString().toLowerCase()) {
      'phone' => AuthChannel.phone,
      _ => AuthChannel.email,
    };
  }
}

class _ChallengeRecord {
  _ChallengeRecord({
    required this.id,
    required this.userKey,
    required this.code,
    required this.channel,
    required this.expiresAt,
    required this.attemptsRemaining,
  });

  final String id;
  final String userKey;
  final String code;
  final AuthChannel channel;
  final DateTime expiresAt;
  int attemptsRemaining;
  DateTime? lockedUntil;

  bool isLocked(DateTime now) =>
      lockedUntil != null && now.isBefore(lockedUntil!);
}
