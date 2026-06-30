import 'dart:async';

import 'package:flutter/material.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/auth/auth_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _timer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) {
        widget.onCompleted();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _SplashBackdrop(),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final pulse = reduceMotion ? 0.0 : _controller.value;
                  return CustomPaint(
                    painter: _GlowPainter(pulse: pulse),
                    child: child,
                  );
                },
                child: const SizedBox.expand(),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.9, end: 1),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Hero(
                          tag: 'loyaltyplus-brand',
                          child: _BrandCrest(
                            controller: _controller,
                            reduceMotion: reduceMotion,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          AuthStrings.splashTitle,
                          textAlign: TextAlign.center,
                          style: textTheme.displayLarge?.copyWith(
                            color: AppColors.onBackground,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AuthStrings.splashSubtitle,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.onBackground.withValues(
                              alpha: 0.78,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _LoadingPanel(
                          text: AuthStrings.splashLoading,
                          textTheme: textTheme,
                        ),
                      ],
                    ),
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

class _BrandCrest extends StatelessWidget {
  const _BrandCrest({required this.controller, required this.reduceMotion});

  final AnimationController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = reduceMotion ? 0.0 : controller.value;
        final scale = 0.98 + (0.04 * Curves.easeInOut.transform(t));
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 144,
        height: 144,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: <Color>[AppColors.secondary, AppColors.primary],
            radius: 0.9,
          ),
          border: Border.all(color: AppColors.secondary, width: 1.25),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.24),
              blurRadius: 32,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer.withValues(alpha: 0.45),
                border: Border.all(
                  color: AppColors.onPrimaryContainer.withValues(alpha: 0.28),
                  width: 1,
                ),
              ),
            ),
            const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.onPrimary,
              size: 72,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel({required this.text, required this.textTheme});

  final String text;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              minHeight: 6,
              backgroundColor: AppColors.background.withValues(alpha: 0.7),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackdrop extends StatelessWidget {
  const _SplashBackdrop();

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

class _GlowPainter extends CustomPainter {
  const _GlowPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);

    final primary = Offset(size.width * 0.24, size.height * 0.26);
    final secondary = Offset(size.width * 0.82, size.height * 0.12);
    final tertiary = Offset(size.width * 0.5, size.height * 0.82);

    paint.color = AppColors.primary.withValues(alpha: 0.08 + (0.08 * pulse));
    canvas.drawCircle(primary, size.shortestSide * 0.18, paint);

    paint.color = AppColors.secondary.withValues(alpha: 0.09 + (0.08 * pulse));
    canvas.drawCircle(secondary, size.shortestSide * 0.14, paint);

    paint.color = AppColors.onPrimaryContainer.withValues(
      alpha: 0.07 + (0.04 * pulse),
    );
    canvas.drawCircle(tertiary, size.shortestSide * 0.22, paint);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) {
    return oldDelegate.pulse != pulse;
  }
}
