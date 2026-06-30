import 'package:flutter/foundation.dart';

@immutable
class OtpSession {
  const OtpSession({
    required this.id,
    required this.destination,
    required this.code,
    required this.expiresAt,
    required this.resendAvailableAt,
    required this.attemptsRemaining,
  });

  final String id;
  final String destination;
  final String code;
  final DateTime expiresAt;
  final DateTime resendAvailableAt;
  final int attemptsRemaining;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool get canResend => DateTime.now().isAfter(resendAvailableAt);

  OtpSession copyWith({
    String? id,
    String? destination,
    String? code,
    DateTime? expiresAt,
    DateTime? resendAvailableAt,
    int? attemptsRemaining,
  }) {
    return OtpSession(
      id: id ?? this.id,
      destination: destination ?? this.destination,
      code: code ?? this.code,
      expiresAt: expiresAt ?? this.expiresAt,
      resendAvailableAt: resendAvailableAt ?? this.resendAvailableAt,
      attemptsRemaining: attemptsRemaining ?? this.attemptsRemaining,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'destination': destination,
    'code': code,
    'expiresAt': expiresAt.toIso8601String(),
    'resendAvailableAt': resendAvailableAt.toIso8601String(),
    'attemptsRemaining': attemptsRemaining,
  };

  factory OtpSession.fromJson(Map<String, Object?> json) {
    return OtpSession(
      id: json['id'] as String? ?? '',
      destination: json['destination'] as String? ?? '',
      code: json['code'] as String? ?? '',
      expiresAt:
          DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      resendAvailableAt:
          DateTime.tryParse(json['resendAvailableAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      attemptsRemaining: (json['attemptsRemaining'] as num?)?.toInt() ?? 0,
    );
  }
}
