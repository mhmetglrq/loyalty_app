import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';
import 'package:loyalty_app/features/auth/screens/login_screen.dart';
import 'package:loyalty_app/features/auth/screens/onboarding_screen.dart';
import 'package:loyalty_app/features/auth/screens/otp_screen.dart';
import 'package:loyalty_app/features/auth/screens/profile_setup_screen.dart';
import 'package:loyalty_app/features/auth/screens/splash_screen.dart';

class AuthFlowHost extends ConsumerWidget {
  const AuthFlowHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(authFlowProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: switch (flow.step) {
        AuthStep.splash => SplashScreen(
          key: const ValueKey<AuthStep>(AuthStep.splash),
          onCompleted: () => ref.read(authFlowProvider.notifier).boot(),
        ),
        AuthStep.onboarding => const OnboardingScreen(
          key: ValueKey<AuthStep>(AuthStep.onboarding),
        ),
        AuthStep.login => const LoginScreen(
          key: ValueKey<AuthStep>(AuthStep.login),
        ),
        AuthStep.otp => const OtpScreen(key: ValueKey<AuthStep>(AuthStep.otp)),
        AuthStep.profileSetup => const ProfileSetupScreen(
          key: ValueKey<AuthStep>(AuthStep.profileSetup),
        ),
        AuthStep.complete => const ProfileSetupScreen(
          key: ValueKey<AuthStep>(AuthStep.complete),
          completed: true,
        ),
      },
    );
  }
}
