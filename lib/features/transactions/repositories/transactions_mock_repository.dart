import 'dart:math' as math;

import 'package:loyalty_app/core/error/result.dart';
import 'package:loyalty_app/core/models/transaction.dart';
import 'package:loyalty_app/core/utils/latency_simulator.dart';

import 'transactions_repository.dart';

class MockTransactionsRepository implements TransactionsRepository {
  MockTransactionsRepository({
    math.Random? random,
    DateTime Function()? now,
    LatencySimulator? latencySimulator,
  }) : _random = random ?? math.Random(),
       _now = now ?? DateTime.now,
       _latencySimulator =
           latencySimulator ??
           LatencySimulator(
             minLatency: const Duration(milliseconds: 220),
             maxLatency: const Duration(milliseconds: 480),
             failureRate: 0.08,
           ) {
    _transactions = _seedTransactions();
  }

  final math.Random _random;
  final DateTime Function() _now;
  final LatencySimulator _latencySimulator;

  late List<Transaction> _transactions;

  @override
  List<Transaction> get cachedTransactions =>
      List<Transaction>.unmodifiable(_transactions);

  @override
  Future<Result<List<Transaction>>> fetchTransactions() {
    return _latencySimulator.run<List<Transaction>>(() {
      _transactions = _seedTransactions();
      return cachedTransactions;
    });
  }

  List<Transaction> _seedTransactions() {
    final now = _now();
    final transactions = <Transaction>[];
    var balance = 1960;

    for (var index = 0; index < 72; index++) {
      final createdAt = now.subtract(Duration(hours: index * 9 + (index % 4)));
      final pattern = index % 7;
      final merchantName = _merchantNames[index % _merchantNames.length];
      final referenceCode = _buildReferenceCode(index);

      TransactionType type;
      int points;
      String description;
      String? rewardId;

      switch (pattern) {
        case 0:
        case 1:
        case 2:
          type = TransactionType.earn;
          points = 40 + _random.nextInt(130);
          description = 'Earned points at $merchantName';
          break;
        case 3:
        case 4:
          type = TransactionType.spend;
          points = 120 + _random.nextInt(260);
          description = 'Redeemed rewards at $merchantName';
          rewardId = 'reward_${index % 9}_${index.toString().padLeft(2, '0')}';
          break;
        case 5:
          type = TransactionType.adjustment;
          points = 25 + _random.nextInt(55);
          description = 'Promotional bonus applied';
          break;
        default:
          type = TransactionType.earn;
          points = 75 + _random.nextInt(95);
          description = 'Campaign bonus from $merchantName';
          break;
      }

      if (type == TransactionType.spend) {
        points = -points;
      }

      balance = math.max(0, balance + points);

      transactions.add(
        Transaction(
          id: 'txn_${index.toString().padLeft(3, '0')}',
          userId: 'user_001',
          type: type,
          points: points.abs(),
          description: description,
          createdAt: createdAt,
          merchantName: type == TransactionType.adjustment
              ? null
              : merchantName,
          rewardId: rewardId,
          referenceCode: referenceCode,
          balanceAfter: balance,
        ),
      );
    }

    return transactions.reversed.toList(growable: false);
  }

  String _buildReferenceCode(int index) {
    final segment = (index * 173).toString().padLeft(4, '0');
    return 'LP-$segment-${index % 10}${(index + 3) % 10}';
  }

  static const List<String> _merchantNames = <String>[
    'Aurora Market',
    'Nova Coffee',
    'Amber Atelier',
    'Crimson Bistro',
    'Vault Cinema',
    'Gilded Books',
    'Metro Fuel',
    'Luna Mart',
  ];
}
