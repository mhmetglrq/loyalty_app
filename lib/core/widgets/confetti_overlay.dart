import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ConfettiOverlayController extends ChangeNotifier {
  bool _visible = false;
  Duration _duration = const Duration(milliseconds: 1800);

  bool get isVisible => _visible;
  Duration get duration => _duration;

  void show({Duration duration = const Duration(milliseconds: 1800)}) {
    _duration = duration;
    _visible = true;
    notifyListeners();
    Timer(duration, hide);
  }

  void hide() {
    if (!_visible) {
      return;
    }
    _visible = false;
    notifyListeners();
  }
}

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.child,
    required this.controller,
  });

  final Widget child;
  final ConfettiOverlayController controller;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _animationController.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (widget.controller.isVisible) {
      _animationController.duration = widget.controller.duration;
      _animationController.forward(from: 0);
      return;
    }

    _animationController.stop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        widget.controller,
        _animationController,
      ]),
      builder: (context, child) {
        final visible = widget.controller.isVisible;
        return Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (visible)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: widget.controller.hide,
                  child: CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _animationController.value,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress}) : _random = Random(7);

  final double progress;
  final Random _random;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final baseY = size.height * 0.22;

    for (var i = 0; i < 28; i++) {
      final seed = i / 28;
      final drift = sin((progress * pi * 4) + (seed * pi * 2));
      final x = (size.width * seed) + (drift * 16);
      final fall = progress * size.height * 0.88;
      final y = baseY + fall + (i.isEven ? 0 : 24);
      final rotation = (progress * pi * 2) + seed * pi;
      final color = switch (i % 4) {
        0 => AppColors.secondary,
        1 => AppColors.primary,
        2 => AppColors.onPrimary,
        _ => AppColors.primaryContainer,
      };

      paint.color = color.withValues(alpha: 0.9 - (progress * 0.4));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: 10 + (_random.nextDouble() * 6),
        height: 4 + (_random.nextDouble() * 4),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
