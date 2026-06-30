import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/providers/connectivity_provider.dart';

import '../models/earn_result.dart';
import '../repositories/earn_mock_repository.dart';
import '../repositories/earn_repository.dart';

final earnRepositoryProvider = Provider<EarnRepository>((ref) {
  return MockEarnRepository();
});

final earnNotifierProvider = AsyncNotifierProvider<EarnNotifier, EarnState>(
  EarnNotifier.new,
);

class EarnNotifier extends AsyncNotifier<EarnState> {
  EarnState? _cachedState;

  @override
  Future<EarnState> build() async {
    final state = await _loadState();
    _cachedState = state;
    return state;
  }

  EarnState get _currentState => state.valueOrNull ?? const EarnState();

  Future<void> refresh() async {
    state = const AsyncLoading<EarnState>();
    final previous = _cachedState ?? state.valueOrNull;
    final next = await _loadState();

    if (previous != null &&
        next.featuredMerchants.isEmpty &&
        previous.featuredMerchants.isNotEmpty) {
      state = AsyncData(previous);
      return;
    }

    _cachedState = next;
    state = AsyncData(next);
  }

  void _update(EarnState Function(EarnState current) updater) {
    state = AsyncData(updater(_currentState));
  }

  void updateManualCode(String value) {
    final trimmed = value.trim();
    _update(
      (current) => current.copyWith(
        manualCode: trimmed,
        clearSelectedMerchant: true,
        clearLastResult: true,
        errorMessage: '',
      ),
    );
  }

  void selectMerchant(
    EarnMerchant merchant, {
    EarnScanSource source = EarnScanSource.manual,
  }) {
    _update(
      (current) => current.copyWith(
        manualCode: merchant.displayCode,
        selectedMerchant: merchant,
        clearLastResult: true,
        errorMessage: '',
        entrySource: source,
      ),
    );
  }

  Future<void> previewMerchantCode(
    String merchantCode, {
    EarnScanSource source = EarnScanSource.manual,
  }) async {
    final trimmed = merchantCode.trim();
    if (trimmed.isEmpty) {
      _update(
        (current) => current.copyWith(
          errorMessage: 'Enter a merchant code to continue.',
          clearSelectedMerchant: true,
        ),
      );
      return;
    }

    final repository = ref.read(earnRepositoryProvider);
    _update(
      (current) => current.copyWith(
        isLoading: true,
        errorMessage: '',
        manualCode: trimmed.toUpperCase(),
      ),
    );

    final result = await repository.previewMerchantCode(trimmed);
    switch (result) {
      case Ok<EarnMerchant>(value: final merchant):
        _update(
          (current) => current.copyWith(
            isLoading: false,
            errorMessage: '',
            manualCode: merchant.displayCode,
            selectedMerchant: merchant,
            entrySource: source,
            clearLastResult: true,
          ),
        );
      case Err<EarnMerchant>(failure: final failure):
        _update(
          (current) => current.copyWith(
            isLoading: false,
            errorMessage: failure.message,
            clearSelectedMerchant: true,
            clearLastResult: true,
          ),
        );
    }
  }

  Future<void> selectQuickMerchant(EarnMerchant merchant) async {
    selectMerchant(merchant, source: EarnScanSource.camera);
    await previewMerchantCode(
      merchant.displayCode,
      source: EarnScanSource.camera,
    );
  }

  Future<void> confirmSelectedMerchant({EarnScanSource? source}) async {
    final merchant = _currentState.selectedMerchant;
    if (merchant == null) {
      _update(
        (current) => current.copyWith(
          errorMessage: 'Select a merchant first.',
          isSubmitting: false,
        ),
      );
      return;
    }

    if (ref.read(connectivityProvider).isOffline) {
      _update(
        (current) => current.copyWith(
          errorMessage: const NetworkFailure(
            message: 'Offline mode blocks QR earn confirmations.',
          ).message,
          isSubmitting: false,
        ),
      );
      return;
    }

    final repository = ref.read(earnRepositoryProvider);
    _update(
      (current) => current.copyWith(
        isSubmitting: true,
        errorMessage: '',
        entrySource: source ?? current.entrySource,
      ),
    );

    final result = await repository.confirmEarn(
      merchant: merchant,
      source: source ?? _currentState.entrySource,
    );

    switch (result) {
      case Ok<EarnResult>(value: final earnResult):
        final updatedMerchants = _currentState.featuredMerchants
            .map(
              (item) => item.id == merchant.id
                  ? item.copyWith(
                      balanceAfter: earnResult.balanceAfter,
                      updatedAt: earnResult.createdAt,
                    )
                  : item,
            )
            .toList(growable: false);

        _update(
          (current) => current.copyWith(
            balance: earnResult.balanceAfter,
            featuredMerchants: updatedMerchants,
            manualCode: '',
            clearSelectedMerchant: true,
            clearLastResult: false,
            lastResult: earnResult,
            isSubmitting: false,
            errorMessage: '',
            entrySource: earnResult.source,
          ),
        );
      case Err<EarnResult>(failure: final failure):
        _update(
          (current) => current.copyWith(
            isSubmitting: false,
            errorMessage: failure.message,
          ),
        );
    }
  }

  void clearResult() {
    _update(
      (current) => current.copyWith(
        clearLastResult: true,
        clearSelectedMerchant: true,
        errorMessage: '',
        manualCode: '',
        isSubmitting: false,
      ),
    );
  }

  void seedOfflineState(bool isOffline) {
    _update(
      (current) => current.copyWith(
        errorMessage: isOffline
            ? 'Scanner is blocked while offline. Use manual code entry.'
            : '',
      ),
    );
  }

  Future<EarnState> _loadState() async {
    final repository = ref.read(earnRepositoryProvider);
    final merchantsResult = await repository.fetchFeaturedMerchants();

    return switch (merchantsResult) {
      Ok<List<EarnMerchant>>(value: final merchants) => EarnState(
        balance: repository.currentBalance,
        featuredMerchants: merchants,
      ),
      Err<List<EarnMerchant>>(failure: final failure) => EarnState(
        balance: repository.currentBalance,
        featuredMerchants: repository.cachedMerchants,
        errorMessage: failure.message,
      ),
    };
  }
}
