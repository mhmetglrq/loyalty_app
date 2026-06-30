import 'package:flutter_test/flutter_test.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/repositories/mock_auth_repository.dart';

void main() {
  group('MockAuthRepository', () {
    test('returns a challenge and accepts the generated code', () async {
      final repo = MockAuthRepository();

      final challengeResult = await repo.requestOtp(
        channel: AuthChannel.email,
        identifier: 'new.hero@loyaltyplus.app',
      );

      expect(challengeResult.isOk, isTrue);
      final challenge = challengeResult.value;
      expect(challenge.identifier, 'new.hero@loyaltyplus.app');

      final verifyResult = await repo.verifyOtp(
        challengeId: challenge.id,
        otp: challenge.code,
      );

      expect(verifyResult.isOk, isTrue);
      expect(verifyResult.value.user.identifier, 'new.hero@loyaltyplus.app');
    });

    test('sign out clears the active session', () async {
      final repo = MockAuthRepository();
      final challenge = (await repo.requestOtp(
        channel: AuthChannel.phone,
        identifier: '+905551110000',
      )).value;

      await repo.verifyOtp(challengeId: challenge.id, otp: challenge.code);
      final signOutResult = await repo.signOut();

      expect(signOutResult.isOk, isTrue);
      expect((await repo.restoreSession()).value, isNull);
    });
  });
}
