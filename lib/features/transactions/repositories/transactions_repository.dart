import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/result.dart';

import '../models/transaction.dart';
import 'transactions_mock_repository.dart';

final transactionsRepositoryProvider = Provider<TransactionsRepository>((ref) {
  return MockTransactionsRepository();
});

abstract class TransactionsRepository {
  List<Transaction> get cachedTransactions;

  Future<Result<List<Transaction>>> fetchTransactions();
}
