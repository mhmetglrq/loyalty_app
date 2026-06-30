import 'package:loyalty_app/core/error/failures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/repositories/auth_repository.dart';
import 'package:loyalty_app/features/auth/repositories/auth_mock_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

final authSessionProvider =
    AsyncNotifierProvider<AuthSessionNotifier, AuthSession?>(
      AuthSessionNotifier.new,
    );

final authFlowProvider = StateNotifierProvider<AuthFlowNotifier, AuthFlowState>(
  (ref) {
    return AuthFlowNotifier(ref);
  },
);

class AuthSessionNotifier extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final result = await ref.read(authRepositoryProvider).restoreSession();
    return switch (result) {
      Ok<AuthSession?>(:final value) => value,
      Err<AuthSession?>() => null,
    };
  }
}

class AuthFlowNotifier extends StateNotifier<AuthFlowState> {
  AuthFlowNotifier(this._ref) : super(const AuthFlowState());

  final Ref _ref;

  AuthRepository get _repository => _ref.read(authRepositoryProvider);

  Future<void> boot() async {
    if (state.step != AuthStep.splash) {
      return;
    }

    state = state.copyWith(isBusy: true, errorMessage: '');
    final result = await _repository.restoreSession();
    state = switch (result) {
      Ok<AuthSession?>(:final value) =>
        value == null
            ? state.copyWith(
                step: AuthStep.onboarding,
                isBusy: false,
                clearSession: true,
              )
            : state.copyWith(
                step: value.user.profileComplete
                    ? AuthStep.complete
                    : AuthStep.profileSetup,
                session: value,
                displayName: value.user.displayName,
                photoPath: value.user.photoPath,
                isBusy: false,
              ),
      Err<AuthSession?>(:final failure) => state.copyWith(
        step: AuthStep.onboarding,
        isBusy: false,
        errorMessage: failure.message,
        clearSession: true,
      ),
    };
  }

  void selectOnboardingPage(int page) {
    state = state.copyWith(onboardingPage: page);
  }

  void continueFromOnboarding() {
    state = state.copyWith(step: AuthStep.login, errorMessage: '');
  }

  void selectChannel(AuthChannel channel) {
    state = state.copyWith(channel: channel, errorMessage: '');
  }

  void updateIdentifier(String value) {
    state = state.copyWith(identifier: value, errorMessage: '');
  }

  void updateOtp(String value) {
    state = state.copyWith(otp: value, errorMessage: '');
  }

  void updateDisplayName(String value) {
    state = state.copyWith(displayName: value, errorMessage: '');
  }

  void updatePhotoPath(String? value) {
    state = state.copyWith(photoPath: value, errorMessage: '');
  }

  void selectMockAvatar(String value) {
    state = state.copyWith(photoPath: value, errorMessage: '');
  }

  Future<void> requestOtp() async {
    if (state.identifier.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Enter a valid email or phone number.',
      );
      return;
    }

    state = state.copyWith(isBusy: true, errorMessage: '');
    final result = await _repository.requestOtp(
      channel: state.channel,
      identifier: state.identifier,
    );

    state = switch (result) {
      Ok<AuthChallenge>(:final value) => state.copyWith(
        step: AuthStep.otp,
        challengeId: value.id,
        maskedDestination: value.maskedDestination,
        lastOtpCode: value.code,
        otpExpiresAt: value.expiresAt,
        attemptsRemaining: value.attemptsRemaining,
        otp: '',
        isBusy: false,
        errorMessage: '',
      ),
      Err<AuthChallenge>(:final failure) => state.copyWith(
        isBusy: false,
        errorMessage: failure.message,
      ),
    };
  }

  Future<void> verifyOtp() async {
    final otp = state.otp.trim();
    if (otp.length < 4) {
      state = state.copyWith(
        errorMessage: 'Enter the 6-digit verification code.',
      );
      return;
    }

    if (state.challengeId.isEmpty) {
      state = state.copyWith(errorMessage: 'Request a new OTP first.');
      return;
    }

    state = state.copyWith(isBusy: true, errorMessage: '');
    final result = await _repository.verifyOtp(
      challengeId: state.challengeId,
      otp: otp,
    );

    state = switch (result) {
      Ok<AuthSession>(:final value) => () {
        _ref.invalidate(authSessionProvider);
        return state.copyWith(
          step: value.user.profileComplete
              ? AuthStep.complete
              : AuthStep.profileSetup,
          session: value,
          displayName: value.user.displayName,
          photoPath: value.user.photoPath,
          isBusy: false,
          errorMessage: '',
          clearOtpExpiresAt: true,
          attemptsRemaining: 3,
        );
      }(),
      Err<AuthSession>(:final failure) => switch (failure) {
        UnauthorizedFailure(message: final message)
            when message.toLowerCase().contains('too many attempts') =>
          state.copyWith(
            isBusy: false,
            errorMessage: failure.message,
            attemptsRemaining: 0,
            otpExpiresAt: DateTime.now().add(const Duration(minutes: 5)),
          ),
        ValidationFailure(message: final message)
            when message.toLowerCase().startsWith('invalid otp') =>
          state.copyWith(
            isBusy: false,
            errorMessage: failure.message,
            attemptsRemaining: (state.attemptsRemaining - 1)
                .clamp(0, 3)
                .toInt(),
          ),
        _ => state.copyWith(isBusy: false, errorMessage: failure.message),
      },
    };
  }

  Future<void> completeProfile() async {
    final desiredName = state.displayName.trim().isEmpty
        ? state.session?.user.displayName ?? 'LoyaltyPlus Member'
        : state.displayName.trim();

    state = state.copyWith(isBusy: true, errorMessage: '');
    final result = await _repository.completeProfile(
      displayName: desiredName,
      photoPath: state.photoPath,
    );

    state = switch (result) {
      Ok<AuthSession>(:final value) => () {
        _ref.invalidate(authSessionProvider);
        return state.copyWith(
          step: AuthStep.complete,
          session: value,
          displayName: value.user.displayName,
          photoPath: value.user.photoPath,
          isBusy: false,
          errorMessage: '',
          attemptsRemaining: 3,
        );
      }(),
      Err<AuthSession>(:final failure) => state.copyWith(
        isBusy: false,
        errorMessage: failure.message,
      ),
    };
  }

  Future<void> signOut() async {
    state = state.copyWith(isBusy: true, errorMessage: '');
    final result = await _repository.signOut();
    state = switch (result) {
      Ok<bool>() => () {
        _ref.invalidate(authSessionProvider);
        return const AuthFlowState(step: AuthStep.login);
      }(),
      Err<bool>(:final failure) => state.copyWith(
        isBusy: false,
        errorMessage: failure.message,
      ),
    };
  }

  void resetToLogin() {
    state = const AuthFlowState(step: AuthStep.login);
  }
}
