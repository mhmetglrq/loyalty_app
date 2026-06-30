import 'dart:async';
import 'dart:math';

import '../error/failures.dart';
import '../error/result.dart';

class LatencySimulator {
  LatencySimulator({
    Random? random,
    this.minLatency = const Duration(milliseconds: 200),
    this.maxLatency = const Duration(milliseconds: 500),
    this.failureRate = 0,
  }) : _random = random ?? Random() {
    if (maxLatency < minLatency) {
      throw ArgumentError.value(
        maxLatency,
        'maxLatency',
        'Must be greater than or equal to minLatency.',
      );
    }

    if (failureRate < 0 || failureRate > 1) {
      throw ArgumentError.value(
        failureRate,
        'failureRate',
        'Must be between 0 and 1.',
      );
    }
  }

  final Random _random;
  final Duration minLatency;
  final Duration maxLatency;
  final double failureRate;

  Duration nextDelay() {
    final minMillis = minLatency.inMilliseconds;
    final maxMillis = maxLatency.inMilliseconds;
    if (maxMillis == minMillis) {
      return minLatency;
    }

    final millis = minMillis + _random.nextInt(maxMillis - minMillis + 1);
    return Duration(milliseconds: millis);
  }

  Future<Result<T>> run<T>(FutureOr<T> Function() action) async {
    await Future<void>.delayed(nextDelay());

    if (_shouldFail()) {
      return const Err(NetworkFailure(message: 'Unable to reach the service.'));
    }

    try {
      return Ok(await Future<T>.sync(action));
    } on AppFailure catch (failure) {
      return Err(failure);
    } catch (error) {
      return Err(ServerFailure(message: error.toString()));
    }
  }

  bool _shouldFail() {
    if (failureRate <= 0) {
      return false;
    }

    return _random.nextDouble() < failureRate;
  }
}
