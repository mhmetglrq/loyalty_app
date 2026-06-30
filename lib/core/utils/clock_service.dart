class ClockService {
  ClockService({DateTime? initialServerUtcNow})
    : _utcOffset = initialServerUtcNow == null
          ? Duration.zero
          : initialServerUtcNow.toUtc().difference(DateTime.now().toUtc());

  Duration _utcOffset;

  DateTime nowUtc() => DateTime.now().toUtc().add(_utcOffset);

  DateTime nowLocal() => nowUtc().toLocal();

  void syncFromServer(DateTime serverUtcNow) {
    _utcOffset = serverUtcNow.toUtc().difference(DateTime.now().toUtc());
  }

  Duration remainingUntil(DateTime targetUtc) {
    return targetUtc.toUtc().difference(nowUtc());
  }

  bool hasExpired(DateTime targetUtc) => remainingUntil(targetUtc).isNegative;

  Duration get utcOffset => _utcOffset;
}
