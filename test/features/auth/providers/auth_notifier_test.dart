import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/repositories/mock_auth_repository.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';

void main() {
  test('auth flow transitions from login to otp to profile complete', () async {
    final repo = MockAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(authFlowProvider.notifier);

    notifier.selectChannel(AuthChannel.email);
    notifier.updateIdentifier('new.hero@loyaltyplus.app');
    await notifier.requestOtp();

    expect(container.read(authFlowProvider).step, AuthStep.otp);

    notifier.updateOtp(container.read(authFlowProvider).lastOtpCode);
    await notifier.verifyOtp();

    expect(container.read(authFlowProvider).step, AuthStep.profileSetup);

    notifier.updateDisplayName('Aylin Kaya');
    notifier.selectMockAvatar('Golden helm');
    await notifier.completeProfile();

    expect(container.read(authFlowProvider).step, AuthStep.complete);
    expect(container.read(authFlowProvider).session, isNotNull);
  });
}
