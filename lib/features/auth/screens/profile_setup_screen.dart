import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/auth/auth_strings.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';
import 'package:loyalty_app/features/auth/widgets/auth_brand_header.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.completed = false});

  final bool completed;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final List<String> _avatars = AuthStrings.avatarOptions;
  int _avatarIndex = 0;

  @override
  void initState() {
    super.initState();
    final flow = ref.read(authFlowProvider);
    _nameController.text = flow.displayName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AuthStrings.photo,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _avatars
                      .map(
                        (avatar) => ChoiceChip(
                          selected: avatar == _avatars[_avatarIndex],
                          label: Text(avatar),
                          onSelected: (_) => Navigator.of(context).pop(avatar),
                        ),
                      )
                      .toList(growable: false),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _avatarIndex = _avatars.indexOf(selected).clamp(0, _avatars.length - 1);
    });
  }

  Future<void> _completeProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final notifier = ref.read(authFlowProvider.notifier);
    notifier.updateDisplayName(_nameController.text.trim());
    notifier.selectMockAvatar(_avatars[_avatarIndex]);
    await notifier.completeProfile();
  }

  Future<void> _signOut() async {
    final notifier = ref.read(authFlowProvider.notifier);
    await notifier.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(authFlowProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          AuthStrings.profileTitle,
          style: textTheme.titleLarge?.copyWith(color: AppColors.secondary),
        ),
        actions: [
          TextButton(
            onPressed: flow.isBusy ? null : _signOut,
            child: const Text(AuthStrings.signOut),
          ),
        ],
      ),
      body: Stack(
        children: [
          const _ProfileBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: widget.completed
                      ? _CompletedProfile(
                          flow: flow,
                          textTheme: textTheme,
                          onSignOut: flow.isBusy ? null : _signOut,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AuthBrandHeader(
                              title: AuthStrings.profileTitle,
                              subtitle: AuthStrings.profileSubtitle,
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
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Center(
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            9999,
                                          ),
                                          onTap: flow.isBusy
                                              ? null
                                              : _pickAvatar,
                                          child: Column(
                                            children: [
                                              Container(
                                                width: 100,
                                                height: 100,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient: const LinearGradient(
                                                    colors: <Color>[
                                                      AppColors
                                                          .secondaryContainer,
                                                      AppColors
                                                          .primaryContainer,
                                                    ],
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                  ),
                                                  border: Border.all(
                                                    color: AppColors.secondary,
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    const Icon(
                                                      Icons.person_rounded,
                                                      size: 44,
                                                      color:
                                                          AppColors.onPrimary,
                                                    ),
                                                    Positioned(
                                                      right: 2,
                                                      bottom: 2,
                                                      child: Container(
                                                        width: 28,
                                                        height: 28,
                                                        decoration:
                                                            const BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                              color: AppColors
                                                                  .secondary,
                                                            ),
                                                        child: const Icon(
                                                          Icons.edit_rounded,
                                                          size: 14,
                                                          color: AppColors
                                                              .onSecondary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                _avatars[_avatarIndex],
                                                style: textTheme.labelLarge,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                AuthStrings.photoHint,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: AppColors.onSurface
                                                          .withValues(
                                                            alpha: 0.65,
                                                          ),
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      TextFormField(
                                        controller: _nameController,
                                        textInputAction: TextInputAction.done,
                                        autovalidateMode:
                                            AutovalidateMode.onUserInteraction,
                                        decoration: const InputDecoration(
                                          labelText: AuthStrings.displayName,
                                          prefixIcon: Icon(Icons.badge_rounded),
                                        ),
                                        validator: (String? value) {
                                          if ((value ?? '').trim().isEmpty) {
                                            return AuthStrings.displayName;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      _ProfileInfoRow(flow: flow),
                                      const SizedBox(height: 20),
                                      FilledButton(
                                        onPressed: flow.isBusy
                                            ? null
                                            : _completeProfile,
                                        child: Text(
                                          flow.isBusy
                                              ? AuthStrings.loading
                                              : AuthStrings.completeProfile,
                                        ),
                                      ),
                                      if (flow.hasError) ...[
                                        const SizedBox(height: 16),
                                        _ErrorBanner(
                                          message: flow.errorMessage,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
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

class _CompletedProfile extends StatelessWidget {
  const _CompletedProfile({
    required this.flow,
    required this.textTheme,
    required this.onSignOut,
  });

  final AuthFlowState flow;
  final TextTheme textTheme;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: <Color>[
                      AppColors.primaryContainer,
                      AppColors.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: AppColors.secondary, width: 1),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  size: 60,
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AuthStrings.profileReady,
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(
                flow.session?.user.displayName ?? AuthStrings.authCompleted,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.76),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                flow.identifier.isEmpty
                    ? AuthStrings.authCompleted
                    : AuthStrings.profileFor(flow.identifier),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Devam et'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: onSignOut,
                child: const Text(AuthStrings.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({required this.flow});

  final AuthFlowState flow;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detail = flow.identifier.isEmpty
        ? AuthStrings.profileSubtitle
        : AuthStrings.profileFor(flow.identifier);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.badge_outlined, color: AppColors.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AuthStrings.profileTitle,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ],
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

class _ProfileBackdrop extends StatelessWidget {
  const _ProfileBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.15,
          colors: <Color>[AppColors.surface, AppColors.background],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}
