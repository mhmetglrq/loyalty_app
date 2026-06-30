import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/auth/auth_strings.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';
import 'package:loyalty_app/features/auth/widgets/auth_brand_header.dart';
import 'package:loyalty_app/features/auth/widgets/otp_input_field.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    final notifier = ref.read(authFlowProvider.notifier);
    notifier.updateOtp(_otpController.text.trim());
    await notifier.verifyOtp();
  }

  Future<void> _resendCode() async {
    final notifier = ref.read(authFlowProvider.notifier);
    await notifier.requestOtp();
    if (!mounted) {
      return;
    }
    setState(() {
      _otpController.clear();
    });
  }

  void _changeMethod() {
    ref.read(authFlowProvider.notifier).resetToLogin();
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(authFlowProvider);
    final textTheme = Theme.of(context).textTheme;
    final remainingSeconds = flow.remainingOtpSeconds;
    final hasFullCode = _otpController.text.trim().length == 6;
    final canResend = flow.canResendOtp && !flow.isBusy;
    final canVerify =
        hasFullCode &&
        flow.attemptsRemaining > 0 &&
        remainingSeconds > 0 &&
        !flow.isBusy;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: const Text(AuthStrings.otpTitle),
        actions: [
          TextButton(
            onPressed: _changeMethod,
            child: const Text(AuthStrings.switchMethod),
          ),
        ],
      ),
      body: Stack(
        children: [
          const _OtpBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthBrandHeader(
                        title: AuthStrings.otpTitle,
                        subtitle: AuthStrings.otpSubtitle,
                      ),
                      const SizedBox(height: 24),
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: AppColors.outline,
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _OtpHeaderSummary(
                                flow: flow,
                                textTheme: textTheme,
                              ),
                              const SizedBox(height: 20),
                              OtpInputField(
                                onChanged: (String value) {
                                  setState(() {
                                    _otpController.text = value;
                                  });
                                },
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.hourglass_bottom_rounded,
                                    size: 18,
                                    color: AppColors.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      remainingSeconds > 0
                                          ? AuthStrings.resendCountdown(
                                              remainingSeconds,
                                            )
                                          : AuthStrings.resendAvailable,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: remainingSeconds > 0
                                            ? AppColors.secondary
                                            : AppColors.onSurface.withValues(
                                                alpha: 0.72,
                                              ),
                                      ),
                                    ),
                                  ),
                                  if (flow.attemptsRemaining > 0)
                                    Text(
                                      '${flow.attemptsRemaining}/3',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: AppColors.onSurface.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: canVerify ? _verifyCode : null,
                                child: Text(
                                  flow.isBusy
                                      ? AuthStrings.loading
                                      : AuthStrings.verifyCode,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: canResend ? _resendCode : null,
                                child: const Text(AuthStrings.resendCode),
                              ),
                              if (flow.attemptsRemaining == 0) ...[
                                const SizedBox(height: 12),
                                Text(
                                  remainingSeconds > 0
                                      ? AuthStrings.resendCountdown(
                                          remainingSeconds,
                                        )
                                      : AuthStrings.resendAvailable,
                                  textAlign: TextAlign.center,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (flow.hasError) ...[
                        const SizedBox(height: 16),
                        _ErrorBanner(message: flow.errorMessage),
                      ],
                      const SizedBox(height: 16),
                      _OtpSupportCard(
                        destination: flow.maskedDestination,
                        remainingSeconds: remainingSeconds,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpHeaderSummary extends StatelessWidget {
  const _OtpHeaderSummary({required this.flow, required this.textTheme});

  final AuthFlowState flow;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final destination = flow.maskedDestination.isEmpty
        ? AuthStrings.requestOtpFirst
        : AuthStrings.maskedDestination(flow.maskedDestination);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          destination,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.secondary),
        ),
        const SizedBox(height: 12),
        Text(
          AuthStrings.otpSubtitle,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.onSurface.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpSupportCard extends StatelessWidget {
  const _OtpSupportCard({
    required this.destination,
    required this.remainingSeconds,
  });

  final String destination;
  final int remainingSeconds;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AuthStrings.codeSent,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              destination.isEmpty
                  ? AuthStrings.requestOtpFirst
                  : AuthStrings.maskedDestination(destination),
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurface.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              remainingSeconds > 0
                  ? AuthStrings.resendCountdown(remainingSeconds)
                  : AuthStrings.resendAvailable,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpBackdrop extends StatelessWidget {
  const _OtpBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.2,
          colors: <Color>[AppColors.surface, AppColors.background],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}
