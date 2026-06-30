import 'dart:async';

import 'package:flutter/foundation.dart';

enum ConnectivityStatus { unknown, online, offline }

extension ConnectivityStatusX on ConnectivityStatus {
  bool get isOnline => this == ConnectivityStatus.online;
  bool get isOffline => this == ConnectivityStatus.offline;
}

class ConnectivityService extends ChangeNotifier {
  ConnectivityService({
    ConnectivityStatus initialStatus = ConnectivityStatus.unknown,
  }) : _status = initialStatus;

  ConnectivityStatus _status;
  final StreamController<ConnectivityStatus> _controller =
      StreamController<ConnectivityStatus>.broadcast();

  ConnectivityStatus get status => _status;
  bool get isOnline => _status == ConnectivityStatus.online;
  bool get isOffline => _status == ConnectivityStatus.offline;

  Stream<ConnectivityStatus> get stream async* {
    yield _status;
    yield* _controller.stream.distinct();
  }

  void setStatus(ConnectivityStatus status) {
    if (status == _status) {
      return;
    }

    _status = status;
    _controller.add(status);
    notifyListeners();
  }

  void setOnline() => setStatus(ConnectivityStatus.online);

  void setOffline() => setStatus(ConnectivityStatus.offline);

  void setUnknown() => setStatus(ConnectivityStatus.unknown);

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }
}
