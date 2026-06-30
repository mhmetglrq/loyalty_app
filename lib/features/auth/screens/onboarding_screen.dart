import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/auth/auth_strings.dart';
import 'package:loyalty_app/features/auth/models/auth_state.dart';
import 'package:loyalty_app/features/auth/providers/auth_notifier.dart';
import 'package:loyalty_app/features/auth/widgets/auth_brand_header.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const List<AuthOnboardingPage> _pages = <AuthOnboardingPage>[
    AuthOnboardingPage(
      title: AuthStrings.onboardingOneTitle,
      description: AuthStrings.onboardingOneBody,
      icon: Icons.qr_code_scanner_rounded,
    ),
    AuthOnboardingPage(
      title: AuthStrings.onboardingTwoTitle,
      description: AuthStrings.onboardingTwoBody,
      icon: Icons.card_giftcard_rounded,
    ),
    AuthOnboardingPage(
      title: AuthStrings.onboardingThreeTitle,
      description: AuthStrings.onboardingThreeBody,
      icon: Icons.timeline_rounded,
    ),
  ];

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final initialPage = ref.read(authFlowProvider).onboardingPage;
    _pageController = PageController(
      initialPage: initialPage
          .clamp(0, OnboardingScreen._pages.length - 1)
          .toInt(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _continue() {
    ref.read(authFlowProvider.notifier).continueFromOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(authFlowProvider);
    final textTheme = Theme.of(context).textTheme;
    final currentPage = flow.onboardingPage
        .clamp(0, OnboardingScreen._pages.length - 1)
        .toInt();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _OnboardingBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: AuthBrandHeader(
                        title: AuthStrings.appTitle,
                        subtitle: AuthStrings.splashSubtitle,
                        trailing: TextButton(
                          onPressed: _continue,
                          child: const Text(AuthStrings.onboardingSkip),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: OnboardingScreen._pages.length,
                        onPageChanged: (int index) {
                          ref
                              .read(authFlowProvider.notifier)
                              .selectOnboardingPage(index);
                        },
                        itemBuilder: (context, index) {
                          final page = OnboardingScreen._pages[index];
                          return _OnboardingSlide(
                            page: page,
                            stepIndex: index + 1,
                            stepCount: OnboardingScreen._pages.length,
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List<Widget>.generate(
                                OnboardingScreen._pages.length,
                                (int index) {
                                  final bool selected = index == currentPage;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    width: selected ? 24 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.secondary
                                          : AppColors.outline.withValues(
                                              alpha: 0.55,
                                            ),
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                  );
                                },
                              ),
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
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      AuthStrings.onboardingContinue,
                                      textAlign: TextAlign.center,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: _continue,
                                      child: const Text(
                                        AuthStrings.onboardingContinue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.page,
    required this.stepIndex,
    required this.stepCount,
  });

  final AuthOnboardingPage page;
  final int stepIndex;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(
                            color: AppColors.secondary,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '$stepIndex / $stepCount',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 56,
                        height: 56,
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
                          border: Border.all(
                            color: AppColors.secondary,
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          page.icon,
                          color: AppColors.onPrimary,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    page.description,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: <Widget>[
                      Expanded(
                        child: _BenefitChip(
                          icon: Icons.verified_rounded,
                          label: AuthStrings.sendCode,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _BenefitChip(
                          icon: Icons.auto_awesome_rounded,
                          label: AuthStrings.onboardingTwoTitle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitChip extends StatelessWidget {
  const _BenefitChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingBackdrop extends StatelessWidget {
  const _OnboardingBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.background,
            AppColors.surface,
            AppColors.background,
          ],
          stops: <double>[0, 0.55, 1],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}
