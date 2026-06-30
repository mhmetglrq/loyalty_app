import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';

abstract class AuthRepository {
  Future<Result<AuthSession?>> restoreSession();

  Future<Result<AuthChallenge>> requestOtp({
    required AuthChannel channel,
    required String identifier,
  });

  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  });

  Future<Result<AuthSession>> completeProfile({
    required String displayName,
    String? photoPath,
  });

  Future<Result<bool>> signOut();
}
