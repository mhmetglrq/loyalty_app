import 'package:flutter/material.dart';

enum AuthChannel { email, phone }

enum AuthStep { splash, onboarding, login, otp, profileSetup, complete }

class AuthUser {
  const AuthUser({
    required this.id,
    required this.displayName,
    required this.identifier,
    required this.channel,
    required this.profileComplete,
    required this.createdAt,
    this.photoPath,
  });

  final String id;
  final String displayName;
  final String identifier;
  final AuthChannel channel;
  final bool profileComplete;
  final DateTime createdAt;
  final String? photoPath;

  AuthUser copyWith({
    String? id,
    String? displayName,
    String? identifier,
    AuthChannel? channel,
    bool? profileComplete,
    DateTime? createdAt,
    String? photoPath,
    bool clearPhotoPath = false,
  }) {
    return AuthUser(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      identifier: identifier ?? this.identifier,
      channel: channel ?? this.channel,
      profileComplete: profileComplete ?? this.profileComplete,
      createdAt: createdAt ?? this.createdAt,
      photoPath: clearPhotoPath ? null : photoPath ?? this.photoPath,
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.user,
    required this.token,
    required this.issuedAt,
  });

  final AuthUser user;
  final String token;
  final DateTime issuedAt;

  AuthSession copyWith({AuthUser? user, String? token, DateTime? issuedAt}) {
    return AuthSession(
      user: user ?? this.user,
      token: token ?? this.token,
      issuedAt: issuedAt ?? this.issuedAt,
    );
  }
}

class AuthChallenge {
  const AuthChallenge({
    required this.id,
    required this.identifier,
    required this.channel,
    required this.maskedDestination,
    required this.code,
    required this.expiresAt,
    required this.attemptsRemaining,
    this.lockedUntil,
  });

  final String id;
  final String identifier;
  final AuthChannel channel;
  final String maskedDestination;
  final String code;
  final DateTime expiresAt;
  final int attemptsRemaining;
  final DateTime? lockedUntil;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  AuthChallenge copyWith({
    String? id,
    String? identifier,
    AuthChannel? channel,
    String? maskedDestination,
    String? code,
    DateTime? expiresAt,
    int? attemptsRemaining,
    DateTime? lockedUntil,
    bool clearLockedUntil = false,
  }) {
    return AuthChallenge(
      id: id ?? this.id,
      identifier: identifier ?? this.identifier,
      channel: channel ?? this.channel,
      maskedDestination: maskedDestination ?? this.maskedDestination,
      code: code ?? this.code,
      expiresAt: expiresAt ?? this.expiresAt,
      attemptsRemaining: attemptsRemaining ?? this.attemptsRemaining,
      lockedUntil: clearLockedUntil ? null : lockedUntil ?? this.lockedUntil,
    );
  }
}

class AuthFlowState {
  const AuthFlowState({
    this.step = AuthStep.splash,
    this.channel = AuthChannel.email,
    this.onboardingPage = 0,
    this.identifier = '',
    this.otp = '',
    this.displayName = '',
    this.photoPath,
    this.challengeId = '',
    this.maskedDestination = '',
    this.lastOtpCode = '',
    this.otpExpiresAt,
    this.attemptsRemaining = 3,
    this.errorMessage = '',
    this.isBusy = false,
    this.session,
  });

  final AuthStep step;
  final AuthChannel channel;
  final int onboardingPage;
  final String identifier;
  final String otp;
  final String displayName;
  final String? photoPath;
  final String challengeId;
  final String maskedDestination;
  final String lastOtpCode;
  final DateTime? otpExpiresAt;
  final int attemptsRemaining;
  final String errorMessage;
  final bool isBusy;
  final AuthSession? session;

  bool get hasError => errorMessage.isNotEmpty;

  bool get canResendOtp {
    final expiresAt = otpExpiresAt;
    return expiresAt == null || DateTime.now().isAfter(expiresAt);
  }

  int get remainingOtpSeconds {
    final expiresAt = otpExpiresAt;
    if (expiresAt == null) {
      return 0;
    }
    final seconds = expiresAt.difference(DateTime.now()).inSeconds;
    return seconds.clamp(0, 300).toInt();
  }

  bool get requiresProfileCompletion =>
      session != null && !session!.user.profileComplete;

  AuthFlowState copyWith({
    AuthStep? step,
    AuthChannel? channel,
    int? onboardingPage,
    String? identifier,
    String? otp,
    String? displayName,
    String? photoPath,
    bool clearPhotoPath = false,
    String? challengeId,
    String? maskedDestination,
    String? lastOtpCode,
    DateTime? otpExpiresAt,
    bool clearOtpExpiresAt = false,
    int? attemptsRemaining,
    String? errorMessage,
    bool? isBusy,
    AuthSession? session,
    bool clearSession = false,
  }) {
    return AuthFlowState(
      step: step ?? this.step,
      channel: channel ?? this.channel,
      onboardingPage: onboardingPage ?? this.onboardingPage,
      identifier: identifier ?? this.identifier,
      otp: otp ?? this.otp,
      displayName: displayName ?? this.displayName,
      photoPath: clearPhotoPath ? null : photoPath ?? this.photoPath,
      challengeId: challengeId ?? this.challengeId,
      maskedDestination: maskedDestination ?? this.maskedDestination,
      lastOtpCode: lastOtpCode ?? this.lastOtpCode,
      otpExpiresAt: clearOtpExpiresAt
          ? null
          : otpExpiresAt ?? this.otpExpiresAt,
      attemptsRemaining: attemptsRemaining ?? this.attemptsRemaining,
      errorMessage: errorMessage ?? this.errorMessage,
      isBusy: isBusy ?? this.isBusy,
      session: clearSession ? null : session ?? this.session,
    );
  }
}

@immutable
class AuthOnboardingPage {
  const AuthOnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
