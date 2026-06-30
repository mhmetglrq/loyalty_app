import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/providers/connectivity_provider.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/confetti_overlay.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/offline_banner.dart';
import 'package:loyalty_app/core/widgets/skeleton_loader.dart';

import '../models/earn_result.dart';
import '../providers/earn_notifier.dart';
import '../providers/scanner_lifecycle_provider.dart';
import 'earn_confirm_sheet.dart';
import 'earn_success_screen.dart';

class EarnScreen extends ConsumerStatefulWidget {
  const EarnScreen({super.key});

  @override
  ConsumerState<EarnScreen> createState() => _EarnScreenState();
}

class _EarnScreenState extends ConsumerState<EarnScreen> {
  final ConfettiOverlayController _confettiController =
      ConfettiOverlayController();
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(scannerLifecycleProvider.notifier).attach();
    });
  }

  @override
  void dispose() {
    ref.read(scannerLifecycleProvider.notifier).detach();
    _confettiController.hide();
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = ref.watch(connectivityProvider);
    final scannerState = ref.watch(scannerLifecycleProvider);
    final earnAsync = ref.watch(earnNotifierProvider);

    ref.listen<AsyncValue<EarnState>>(earnNotifierProvider, (previous, next) {
      final previousResult = previous?.valueOrNull?.lastResult;
      final nextResult = next.valueOrNull?.lastResult;
      final manualCode = next.valueOrNull?.manualCode ?? '';

      if (_codeController.text != manualCode) {
        _codeController.value = TextEditingValue(
          text: manualCode,
          selection: TextSelection.collapsed(offset: manualCode.length),
        );
      }

      if (previousResult == null && nextResult != null) {
        _confettiController.show();
      }
    });

    return ConfettiOverlay(
      controller: _confettiController,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.onBackground,
          elevation: 0,
          title: const Text('Earn points'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: () {
                unawaited(ref.read(earnNotifierProvider.notifier).refresh());
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: earnAsync.when(
          loading: _buildLoading,
          error: (error, stackTrace) {
            return _EarnShell(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ErrorBanner(
                    title: 'Earn request failed',
                    message: error.toString(),
                    actionLabel: 'Retry',
                    onAction: () {
                      unawaited(
                        ref.read(earnNotifierProvider.notifier).refresh(),
                      );
                    },
                  ),
                ),
              ),
            );
          },
          data: (state) {
            if (state.hasSuccess && state.lastResult != null) {
              return _EarnShell(
                child: EarnSuccessScreen(
                  result: state.lastResult!,
                  onScanAgain: () {
                    ref.read(earnNotifierProvider.notifier).clearResult();
                    _codeFocusNode.requestFocus();
                  },
                  onClose: () {
                    ref.read(earnNotifierProvider.notifier).clearResult();
                  },
                ),
              );
            }

            return _EarnShell(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const _ScannerBackdrop(),
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 840;
                        final contentWidth = isWide ? 760.0 : double.infinity;

                        return Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: contentWidth),
                            child: Column(
                              children: [
                                if (connectivity.isOffline)
                                  const OfflineBanner(
                                    title: 'Offline mode',
                                    message:
                                        'QR confirmation is blocked until the connection returns. Use manual code entry.',
                                  ),
                                if (connectivity.isOffline)
                                  const SizedBox(height: 16),
                                Expanded(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _ScannerPanel(
                                          scannerState: scannerState,
                                          onDemoScan:
                                              state.featuredMerchants.isEmpty
                                              ? null
                                              : () {
                                                  final notifier = ref.read(
                                                    earnNotifierProvider
                                                        .notifier,
                                                  );
                                                  unawaited(
                                                    notifier
                                                        .selectQuickMerchant(
                                                          state
                                                              .featuredMerchants
                                                              .first,
                                                        ),
                                                  );
                                                },
                                        ),
                                        const SizedBox(height: 16),
                                        _BalanceCard(balance: state.balance),
                                        const SizedBox(height: 16),
                                        _ManualEntryCard(
                                          controller: _codeController,
                                          focusNode: _codeFocusNode,
                                          isLoading: state.isLoading,
                                          isSubmitting: state.isSubmitting,
                                          onChanged: (value) {
                                            ref
                                                .read(
                                                  earnNotifierProvider.notifier,
                                                )
                                                .updateManualCode(value);
                                          },
                                          onSubmitted: (value) {
                                            final notifier = ref.read(
                                              earnNotifierProvider.notifier,
                                            );
                                            unawaited(
                                              notifier.previewMerchantCode(
                                                value,
                                              ),
                                            );
                                          },
                                          onPreview: () {
                                            final notifier = ref.read(
                                              earnNotifierProvider.notifier,
                                            );
                                            unawaited(
                                              notifier.previewMerchantCode(
                                                _codeController.text,
                                              ),
                                            );
                                          },
                                          onConfirm: state.canConfirm
                                              ? () async {
                                                  final notifier = ref.read(
                                                    earnNotifierProvider
                                                        .notifier,
                                                  );
                                                  final merchant =
                                                      state.selectedMerchant;
                                                  if (merchant == null) {
                                                    return;
                                                  }

                                                  final shouldConfirm =
                                                      await showModalBottomSheet<
                                                        bool
                                                      >(
                                                        context: context,
                                                        isScrollControlled:
                                                            true,
                                                        backgroundColor:
                                                            AppColors
                                                                .background,
                                                        shape: const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.vertical(
                                                                top:
                                                                    Radius.circular(
                                                                      20,
                                                                    ),
                                                              ),
                                                        ),
                                                        builder: (sheetContext) {
                                                          return EarnConfirmSheet(
                                                            merchant: merchant,
                                                            balanceBefore:
                                                                state.balance,
                                                            onConfirm: () {
                                                              Navigator.of(
                                                                sheetContext,
                                                              ).pop(true);
                                                            },
                                                          );
                                                        },
                                                      );

                                                  if (!context.mounted) {
                                                    return;
                                                  }

                                                  if (shouldConfirm == true) {
                                                    await notifier
                                                        .confirmSelectedMerchant(
                                                          source:
                                                              state.entrySource,
                                                        );
                                                  }
                                                }
                                              : null,
                                          confirmLabel: state.hasSelection
                                              ? 'Confirm earn'
                                              : 'Preview merchant',
                                        ),
                                        const SizedBox(height: 16),
                                        _FeaturedMerchantsCard(
                                          merchants: state.featuredMerchants,
                                          onMerchantTap: (merchant) {
                                            final notifier = ref.read(
                                              earnNotifierProvider.notifier,
                                            );
                                            unawaited(
                                              notifier.selectQuickMerchant(
                                                merchant,
                                              ),
                                            );
                                          },
                                        ),
                                        if (state.errorMessage.isNotEmpty) ...[
                                          const SizedBox(height: 16),
                                          ErrorBanner(
                                            title: 'Earn request failed',
                                            message: state.errorMessage,
                                            onDismiss: () {
                                              ref
                                                  .read(
                                                    earnNotifierProvider
                                                        .notifier,
                                                  )
                                                  .clearResult();
                                            },
                                          ),
                                        ],
                                        const SizedBox(height: 24),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 16),
            SkeletonCard(height: 260, borderRadius: 16),
            SizedBox(height: 16),
            SkeletonCard(height: 120, borderRadius: 16),
            SizedBox(height: 16),
            SkeletonCard(height: 190, borderRadius: 16),
          ],
        ),
      ),
    );
  }
}

class _EarnShell extends StatelessWidget {
  const _EarnShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [child]);
  }
}

class _ScannerBackdrop extends StatelessWidget {
  const _ScannerBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            AppColors.primaryContainer,
            AppColors.background,
          ],
        ),
      ),
    );
  }
}

class _ScannerPanel extends StatelessWidget {
  const _ScannerPanel({required this.scannerState, required this.onDemoScan});

  final ScannerLifecycleState scannerState;
  final VoidCallback? onDemoScan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.qr_code_scanner_rounded,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  scannerState.cameraPaused
                      ? 'Scanner paused'
                      : 'Scanner ready',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (onDemoScan != null)
                TextButton(
                  onPressed: onDemoScan,
                  child: const Text('Demo scan'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondary, width: 1),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: CustomPaint(painter: _ReticlePainter()),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.qr_code_rounded,
                          size: 72,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Align merchant QR inside the frame',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final path = Path();
    const corner = 28.0;

    path
      ..moveTo(0, corner)
      ..lineTo(0, 0)
      ..lineTo(corner, 0)
      ..moveTo(size.width - corner, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, corner)
      ..moveTo(0, size.height - corner)
      ..lineTo(0, size.height)
      ..lineTo(corner, size.height)
      ..moveTo(size.width - corner, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, size.height - corner);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current balance', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Text(
            balance.toString(),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualEntryCard extends StatelessWidget {
  const _ManualEntryCard({
    required this.controller,
    required this.focusNode,
    required this.isLoading,
    required this.isSubmitting,
    required this.onChanged,
    required this.onSubmitted,
    required this.onPreview,
    required this.onConfirm,
    required this.confirmLabel,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLoading;
  final bool isSubmitting;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onPreview;
  final Future<void> Function()? onConfirm;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Manual merchant code',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Merchant code',
              hintText: 'VMART-1024',
            ),
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading ? null : onPreview,
                  child: const Text('Preview'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: isSubmitting || onConfirm == null
                      ? null
                      : () {
                          unawaited(onConfirm!.call());
                        },
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeaturedMerchantsCard extends StatelessWidget {
  const _FeaturedMerchantsCard({
    required this.merchants,
    required this.onMerchantTap,
  });

  final List<EarnMerchant> merchants;
  final ValueChanged<EarnMerchant> onMerchantTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Featured merchants',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (merchants.isEmpty)
            Text(
              'No merchants available right now.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onBackground,
              ),
            )
          else
            SizedBox(
              height: 136,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: merchants.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final merchant = merchants[index];
                  return SizedBox(
                    width: 220,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onMerchantTap(merchant),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.outline,
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              merchant.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              merchant.tagline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onBackground,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '+${merchant.pointsPreview} pts',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
