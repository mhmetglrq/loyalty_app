import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';

import '../repositories/merchants_repository.dart';

final merchantsFilterProvider =
    StateNotifierProvider<MerchantsFilterNotifier, MerchantsFilterState>((ref) {
      return MerchantsFilterNotifier();
    });

final merchantsNotifierProvider =
    AsyncNotifierProvider<MerchantsNotifier, MerchantsState>(
      MerchantsNotifier.new,
    );

@immutable
class MerchantsFilterState {
  const MerchantsFilterState({this.query = '', this.selectedCity});

  final String query;
  final String? selectedCity;

  MerchantsFilterState copyWith({
    String? query,
    String? selectedCity,
    bool clearSelectedCity = false,
  }) {
    return MerchantsFilterState(
      query: query ?? this.query,
      selectedCity: clearSelectedCity
          ? null
          : selectedCity ?? this.selectedCity,
    );
  }
}

class MerchantsFilterNotifier extends StateNotifier<MerchantsFilterState> {
  MerchantsFilterNotifier() : super(const MerchantsFilterState());

  void updateQuery(String value) {
    state = state.copyWith(query: value);
  }

  void selectCity(String? city) {
    if (state.selectedCity == city) {
      state = state.copyWith(clearSelectedCity: true);
      return;
    }

    state = state.copyWith(selectedCity: city);
  }

  void clear() {
    state = const MerchantsFilterState();
  }
}

@immutable
class MerchantsState {
  const MerchantsState({
    required this.snapshot,
    required this.loadedAt,
    this.selectedMerchantId,
    this.errorMessage,
    this.isRefreshing = false,
  });

  final MerchantsSnapshot snapshot;
  final DateTime loadedAt;
  final String? selectedMerchantId;
  final String? errorMessage;
  final bool isRefreshing;

  List<Merchant> get merchants => snapshot.merchants;

  Merchant? get selectedMerchant => selectedMerchantId == null
      ? null
      : snapshot.merchantById(selectedMerchantId!);

  List<String> get cities => snapshot.cities();

  List<Merchant> merchantsForFilter({required String query, String? city}) {
    final normalizedQuery = query.trim().toLowerCase();
    return snapshot.merchants
        .where((merchant) {
          final cityMatches = city == null || merchant.city == city;
          if (!cityMatches) {
            return false;
          }

          if (normalizedQuery.isEmpty) {
            return true;
          }

          return merchant.searchableText.contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  MerchantsState copyWith({
    MerchantsSnapshot? snapshot,
    DateTime? loadedAt,
    String? selectedMerchantId,
    bool clearSelectedMerchantId = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? isRefreshing,
  }) {
    return MerchantsState(
      snapshot: snapshot ?? this.snapshot,
      loadedAt: loadedAt ?? this.loadedAt,
      selectedMerchantId: clearSelectedMerchantId
          ? null
          : selectedMerchantId ?? this.selectedMerchantId,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  bool get hasError => errorMessage != null;
}

class MerchantsNotifier extends AsyncNotifier<MerchantsState> {
  @override
  Future<MerchantsState> build() async {
    return _loadState();
  }

  Future<void> refresh() async {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        current.copyWith(isRefreshing: true, clearErrorMessage: true),
      );
    } else {
      state = const AsyncLoading<MerchantsState>();
    }

    state = await AsyncValue.guard(_loadState);
  }

  void selectMerchant(String? merchantId) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    state = AsyncData(
      current.copyWith(selectedMerchantId: merchantId, clearErrorMessage: true),
    );
  }

  void clearSelection() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    state = AsyncData(current.copyWith(clearSelectedMerchantId: true));
  }

  Future<MerchantsState> _loadState() async {
    final repository = ref.read(merchantsRepositoryProvider);
    final result = await repository.fetchMerchants();

    return switch (result) {
      Ok<MerchantsSnapshot>(value: final snapshot) => MerchantsState(
        snapshot: snapshot,
        loadedAt: snapshot.loadedAt,
        selectedMerchantId:
            state.valueOrNull?.selectedMerchantId ??
            snapshot.merchants.firstOrNull?.id,
      ),
      Err<MerchantsSnapshot>(failure: final failure) => _stateFromFailure(
        repository.cachedSnapshot,
        failure.message,
      ),
    };
  }

  MerchantsState _stateFromFailure(MerchantsSnapshot snapshot, String message) {
    if (snapshot.merchants.isEmpty) {
      throw StateError(message);
    }

    return MerchantsState(
      snapshot: snapshot,
      loadedAt: snapshot.loadedAt,
      selectedMerchantId:
          state.valueOrNull?.selectedMerchantId ?? snapshot.merchants.first.id,
      errorMessage: message,
    );
  }
}

extension _FirstOrNullExtension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
