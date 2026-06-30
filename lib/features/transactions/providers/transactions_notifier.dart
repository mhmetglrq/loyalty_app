import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/transaction.dart';
import 'package:loyalty_app/core/utils/date_utils.dart';

import '../repositories/transactions_repository.dart';

final transactionsFilterProvider =
    StateNotifierProvider<TransactionsFilterNotifier, TransactionsFilterState>((
      ref,
    ) {
      return TransactionsFilterNotifier();
    });

final transactionsNotifierProvider =
    AsyncNotifierProvider<TransactionsNotifier, TransactionsState>(
      TransactionsNotifier.new,
    );

class TransactionsFilterState {
  const TransactionsFilterState({this.type, this.dateRange});

  final TransactionType? type;
  final DateTimeRange? dateRange;

  bool get hasFilters => type != null || dateRange != null;

  bool matches(Transaction transaction) {
    if (type != null && transaction.type != type) {
      return false;
    }

    final range = dateRange;
    if (range == null) {
      return true;
    }

    final createdAt = transaction.createdAt;
    final start = range.start.startOfDay();
    final end = range.end.endOfDay();
    return !createdAt.isBefore(start) && !createdAt.isAfter(end);
  }

  TransactionsFilterState copyWith({
    TransactionType? type,
    bool clearType = false,
    DateTimeRange? dateRange,
    bool clearDateRange = false,
  }) {
    return TransactionsFilterState(
      type: clearType ? null : type ?? this.type,
      dateRange: clearDateRange ? null : dateRange ?? this.dateRange,
    );
  }
}

class TransactionsFilterNotifier
    extends StateNotifier<TransactionsFilterState> {
  TransactionsFilterNotifier() : super(const TransactionsFilterState());

  void selectType(TransactionType? type) {
    if (state.type == type) {
      state = state.copyWith(clearType: true);
      return;
    }

    state = state.copyWith(type: type);
  }

  void selectDateRange(DateTimeRange? range) {
    state = state.copyWith(dateRange: range, clearDateRange: range == null);
  }

  void clear() {
    state = const TransactionsFilterState();
  }
}

class TransactionsState {
  const TransactionsState({
    required this.allTransactions,
    required this.visibleTransactions,
    required this.totalFilteredCount,
    required this.page,
    required this.pageSize,
    required this.lastSyncedAt,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<Transaction> allTransactions;
  final List<Transaction> visibleTransactions;
  final int totalFilteredCount;
  final int page;
  final int pageSize;
  final DateTime lastSyncedAt;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasMore => visibleTransactions.length < totalFilteredCount;

  bool get isEmpty => visibleTransactions.isEmpty;

  TransactionsState copyWith({
    List<Transaction>? allTransactions,
    List<Transaction>? visibleTransactions,
    int? totalFilteredCount,
    int? page,
    int? pageSize,
    DateTime? lastSyncedAt,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return TransactionsState(
      allTransactions: allTransactions ?? this.allTransactions,
      visibleTransactions: visibleTransactions ?? this.visibleTransactions,
      totalFilteredCount: totalFilteredCount ?? this.totalFilteredCount,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  static TransactionsState empty({String? errorMessage}) {
    return TransactionsState(
      allTransactions: const <Transaction>[],
      visibleTransactions: const <Transaction>[],
      totalFilteredCount: 0,
      page: 1,
      pageSize: 10,
      lastSyncedAt: DateTime.fromMillisecondsSinceEpoch(0),
      errorMessage: errorMessage,
    );
  }

  static TransactionsState fromSource({
    required List<Transaction> allTransactions,
    required TransactionsFilterState filters,
    int page = 1,
    int pageSize = 10,
    DateTime? lastSyncedAt,
    bool isRefreshing = false,
    bool isLoadingMore = false,
    String? errorMessage,
  }) {
    final filteredTransactions = allTransactions
        .where(filters.matches)
        .toList(growable: false);
    final safePage = math.max(1, page);
    final visibleCount = math.min(
      filteredTransactions.length,
      safePage * pageSize,
    );
    return TransactionsState(
      allTransactions: List<Transaction>.unmodifiable(allTransactions),
      visibleTransactions: List<Transaction>.unmodifiable(
        filteredTransactions.take(visibleCount).toList(growable: false),
      ),
      totalFilteredCount: filteredTransactions.length,
      page: safePage,
      pageSize: pageSize,
      lastSyncedAt: lastSyncedAt ?? DateTime.now(),
      isRefreshing: isRefreshing,
      isLoadingMore: isLoadingMore,
      errorMessage: errorMessage,
    );
  }
}

class TransactionsNotifier extends AsyncNotifier<TransactionsState> {
  static const int _pageSize = 10;

  bool _backgroundRefreshStarted = false;

  @override
  Future<TransactionsState> build() async {
    final filters = ref.watch(transactionsFilterProvider);
    final repository = ref.read(transactionsRepositoryProvider);
    final cached = repository.cachedTransactions;

    if (cached.isNotEmpty) {
      if (!_backgroundRefreshStarted) {
        _backgroundRefreshStarted = true;
        unawaited(_refreshFromNetwork(filters, preserveState: true));
      }

      return TransactionsState.fromSource(
        allTransactions: cached,
        filters: filters,
        page: 1,
        pageSize: _pageSize,
        lastSyncedAt: DateTime.now(),
      );
    }

    final result = await repository.fetchTransactions();
    return _stateFromResult(result, filters);
  }

  Future<void> refresh() async {
    final filters = ref.read(transactionsFilterProvider);
    final current = state.valueOrNull;

    if (current != null) {
      state = AsyncData(
        current.copyWith(isRefreshing: true, clearErrorMessage: true),
      );
    }

    await _refreshFromNetwork(filters);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }

    final filters = ref.read(transactionsFilterProvider);
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearErrorMessage: true),
    );
    await Future<void>.delayed(const Duration(milliseconds: 120));
    state = AsyncData(
      TransactionsState.fromSource(
        allTransactions: current.allTransactions,
        filters: filters,
        page: current.page + 1,
        pageSize: current.pageSize,
        lastSyncedAt: current.lastSyncedAt,
        isRefreshing: false,
      ),
    );
  }

  void dismissError() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    state = AsyncData(current.copyWith(clearErrorMessage: true));
  }

  Future<void> _refreshFromNetwork(
    TransactionsFilterState filters, {
    bool preserveState = false,
  }) async {
    final repository = ref.read(transactionsRepositoryProvider);
    final result = await repository.fetchTransactions();

    state = switch (result) {
      Ok<List<Transaction>>(:final value) => AsyncData(
        TransactionsState.fromSource(
          allTransactions: value,
          filters: filters,
          page: preserveState ? (state.valueOrNull?.page ?? 1) : 1,
          pageSize: _pageSize,
          lastSyncedAt: DateTime.now(),
        ),
      ),
      Err<List<Transaction>>(:final failure) => AsyncData(
        _stateAfterFailure(failure),
      ),
    };
  }

  TransactionsState _stateAfterFailure(AppFailure failure) {
    final current = state.valueOrNull;
    if (current != null) {
      return current.copyWith(
        isRefreshing: false,
        isLoadingMore: false,
        errorMessage: failure.message,
      );
    }

    return TransactionsState.empty(errorMessage: failure.message);
  }

  TransactionsState _stateFromResult(
    Result<List<Transaction>> result,
    TransactionsFilterState filters,
  ) {
    return switch (result) {
      Ok<List<Transaction>>(:final value) => TransactionsState.fromSource(
        allTransactions: value,
        filters: filters,
        page: 1,
        pageSize: _pageSize,
        lastSyncedAt: DateTime.now(),
      ),
      Err<List<Transaction>>(:final failure) => TransactionsState.empty(
        errorMessage: failure.message,
      ),
    };
  }
}
