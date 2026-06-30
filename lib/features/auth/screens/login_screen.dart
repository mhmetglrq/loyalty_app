import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/auth/auth_strings.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';
import 'package:loyalty_app/features/auth/widgets/auth_brand_header.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _phoneController = TextEditingController(
    text: AuthStrings.defaultPhone,
  );
  AuthChannel _channel = AuthChannel.email;

  @override
  void dispose() {
    _identifierController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  TextEditingController get _activeController =>
      _channel == AuthChannel.email ? _identifierController : _phoneController;

  String get _activeLabel =>
      _channel == AuthChannel.email ? AuthStrings.email : AuthStrings.phone;

  String get _activeHint => _channel == AuthChannel.email
      ? AuthStrings.identifierHint
      : AuthStrings.phoneHint;

  IconData get _activeIcon => _channel == AuthChannel.email
      ? Icons.alternate_email_rounded
      : Icons.phone_rounded;

  TextInputType get _keyboardType => _channel == AuthChannel.email
      ? TextInputType.emailAddress
      : TextInputType.phone;

  void _toggleChannel(AuthChannel next) {
    if (next == _channel) {
      return;
    }

    setState(() {
      _channel = next;
    });
  }

  Future<void> _sendCode() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final notifier = ref.read(authFlowProvider.notifier);
    notifier.selectChannel(_channel);
    notifier.updateIdentifier(_activeController.text.trim());
    await notifier.requestOtp();
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(authFlowProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _LoginBackdrop(),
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
                        title: AuthStrings.appTitle,
                        subtitle: AuthStrings.splashSubtitle,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        AuthStrings.loginTitle,
                        style: textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AuthStrings.loginSubtitle,
                        style: textTheme.bodyLarge?.copyWith(
                          color: AppColors.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          _PillHint(
                            icon: Icons.lock_outline_rounded,
                            label: AuthStrings.sendCode,
                          ),
                          _PillHint(
                            icon: Icons.shield_rounded,
                            label: AuthStrings.otpTitle,
                          ),
                          _PillHint(
                            icon: Icons.verified_user_rounded,
                            label: AuthStrings.profileTitle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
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
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SegmentedButton<AuthChannel>(
                                  segments: const <ButtonSegment<AuthChannel>>[
                                    ButtonSegment<AuthChannel>(
                                      value: AuthChannel.email,
                                      icon: Icon(Icons.alternate_email_rounded),
                                      label: Text(AuthStrings.email),
                                    ),
                                    ButtonSegment<AuthChannel>(
                                      value: AuthChannel.phone,
                                      icon: Icon(Icons.phone_rounded),
                                      label: Text(AuthStrings.phone),
                                    ),
                                  ],
                                  selected: <AuthChannel>{_channel},
                                  onSelectionChanged:
                                      (Set<AuthChannel> selection) {
                                        _toggleChannel(selection.first);
                                      },
                                ),
                                const SizedBox(height: 20),
                                TextFormField(
                                  controller: _activeController,
                                  keyboardType: _keyboardType,
                                  textInputAction: TextInputAction.done,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  decoration: InputDecoration(
                                    labelText: _activeLabel,
                                    hintText: _activeHint,
                                    prefixIcon: Icon(_activeIcon),
                                  ),
                                  validator: (String? value) {
                                    final text = value?.trim() ?? '';
                                    if (text.isEmpty) {
                                      return AuthStrings.invalidIdentifier;
                                    }
                                    if (_channel == AuthChannel.email &&
                                        !text.contains('@')) {
                                      return AuthStrings.invalidIdentifier;
                                    }
                                    if (_channel == AuthChannel.phone &&
                                        text
                                                .replaceAll(RegExp(r'\D'), '')
                                                .length <
                                            10) {
                                      return AuthStrings.invalidIdentifier;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _channel == AuthChannel.email
                                      ? AuthStrings.identifierHint
                                      : AuthStrings.phoneHint,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurface.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton(
                                  onPressed: flow.isBusy ? null : _sendCode,
                                  child: Text(
                                    flow.isBusy
                                        ? AuthStrings.loading
                                        : AuthStrings.sendCode,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: flow.isBusy
                                      ? null
                                      : () {
                                          _toggleChannel(
                                            _channel == AuthChannel.email
                                                ? AuthChannel.phone
                                                : AuthChannel.email,
                                          );
                                        },
                                  child: const Text(AuthStrings.switchMethod),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (flow.hasError) ...[
                        const SizedBox(height: 16),
                        _ErrorBanner(message: flow.errorMessage),
                      ],
                      if (flow.step == AuthStep.otp) ...[
                        const SizedBox(height: 16),
                        const _OtpHintCard(),
                      ],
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

class _PillHint extends StatelessWidget {
  const _PillHint({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(width: 8),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.onSurface.withValues(alpha: 0.84),
            ),
          ),
        ],
      ),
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

class _OtpHintCard extends StatelessWidget {
  const _OtpHintCard();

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
        child: Row(
          children: [
            const Icon(Icons.sms_rounded, color: AppColors.secondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AuthStrings.otpSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.78),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginBackdrop extends StatelessWidget {
  const _LoginBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.2,
          colors: <Color>[AppColors.surface, AppColors.background],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}
