import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';

import '../models/redeemed_reward.dart';

class RewardQrScreen extends StatelessWidget {
  const RewardQrScreen({super.key, required this.reward});

  final RedeemedReward reward;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          'Reward QR',
          style: textTheme.titleLarge?.copyWith(color: AppColors.secondary),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Hero(
                    tag: 'redeemed-${reward.id}',
                    child: ColoredBox(
                      color: const Color(0xFFF0EDE6),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Text(
                              reward.title,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              reward.partnerName ?? 'Partner reward',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 18),
                            AspectRatio(
                              aspectRatio: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.onPrimary,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.outline,
                                    width: 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: CustomPaint(
                                    painter: _PseudoQrPainter(
                                      seed: reward.redemptionCode,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SelectableText(
                              reward.redemptionCode,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                color: AppColors.onSurface,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(
                        color: AppColors.outline,
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _InfoRow(label: 'Status', value: reward.status.name),
                          const SizedBox(height: 12),
                          _InfoRow(
                            label: 'Expires',
                            value: _countdownLabel(reward.expiresAt),
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(
                            label: 'Notes',
                            value: reward.notes ?? 'Show this code in store.',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: reward.redemptionCode),
                      );
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Code copied to clipboard.'),
                        ),
                      );
                    },
                    child: const Text('Copy code'),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: AppColors.secondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.onSurface),
          ),
        ),
      ],
    );
  }
}

class _PseudoQrPainter extends CustomPainter {
  _PseudoQrPainter({required this.seed})
    : _hash = seed.codeUnits.fold<int>(17, (value, code) {
        return (value * 31) ^ code;
      });

  final String seed;
  final int _hash;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final cells = 21;
    final cellSize = size.shortestSide / cells;
    final offsetX = (size.width - (cellSize * cells)) / 2;
    final offsetY = (size.height - (cellSize * cells)) / 2;

    void drawCell(int x, int y, {required bool filled}) {
      if (!filled) {
        return;
      }
      final rect = Rect.fromLTWH(
        offsetX + (x * cellSize),
        offsetY + (y * cellSize),
        cellSize,
        cellSize,
      );
      canvas.drawRect(rect.deflate(cellSize * 0.08), paint);
    }

    bool cellValue(int x, int y) {
      final seedValue = _hash ^ (x * 97) ^ (y * 53);
      final wave = math.sin((x + y + (_hash % 11)) * 0.7);
      return ((seedValue & 1) == 0) ^ (wave > 0.35);
    }

    paint.color = AppColors.onSurface;
    for (var y = 0; y < cells; y++) {
      for (var x = 0; x < cells; x++) {
        final inFinderTopLeft = x < 7 && y < 7;
        final inFinderTopRight = x >= cells - 7 && y < 7;
        final inFinderBottomLeft = x < 7 && y >= cells - 7;
        if (inFinderTopLeft || inFinderTopRight || inFinderBottomLeft) {
          continue;
        }
        drawCell(x, y, filled: cellValue(x, y));
      }
    }

    _drawFinder(canvas, paint, offsetX, offsetY, cellSize, 0, 0);
    _drawFinder(canvas, paint, offsetX, offsetY, cellSize, cells - 7, 0);
    _drawFinder(canvas, paint, offsetX, offsetY, cellSize, 0, cells - 7);
  }

  void _drawFinder(
    Canvas canvas,
    Paint paint,
    double offsetX,
    double offsetY,
    double cellSize,
    int x,
    int y,
  ) {
    paint.color = AppColors.onSurface;
    canvas.drawRect(
      Rect.fromLTWH(
        offsetX + (x * cellSize),
        offsetY + (y * cellSize),
        cellSize * 7,
        cellSize * 7,
      ),
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.12,
    );
    paint.style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        offsetX + ((x + 1) * cellSize),
        offsetY + ((y + 1) * cellSize),
        cellSize * 5,
        cellSize * 5,
      ),
      paint..color = AppColors.onSurface,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        offsetX + ((x + 2) * cellSize),
        offsetY + ((y + 2) * cellSize),
        cellSize * 3,
        cellSize * 3,
      ),
      paint..color = AppColors.onPrimary,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        offsetX + ((x + 3) * cellSize),
        offsetY + ((y + 3) * cellSize),
        cellSize,
        cellSize,
      ),
      paint..color = AppColors.onSurface,
    );
  }

  @override
  bool shouldRepaint(covariant _PseudoQrPainter oldDelegate) {
    return oldDelegate.seed != seed;
  }
}

String _countdownLabel(DateTime expiresAt) {
  final remaining = expiresAt.difference(DateTime.now());
  if (remaining.isNegative) {
    return 'Expired';
  }

  final days = remaining.inDays;
  final hours = remaining.inHours.remainder(24);
  final minutes = remaining.inMinutes.remainder(60);

  if (days > 0) {
    return 'Expires in ${days}d ${hours}h';
  }
  if (hours > 0) {
    return 'Expires in ${hours}h ${minutes}m';
  }
  return 'Expires in ${minutes}m';
}
