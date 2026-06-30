import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConnectivityStatus { unknown, online, offline }

extension ConnectivityStatusX on ConnectivityStatus {
  bool get isOnline => this == ConnectivityStatus.online;
  bool get isOffline => this == ConnectivityStatus.offline;
}

class ConnectivityNotifier extends StateNotifier<ConnectivityStatus> {
  ConnectivityNotifier() : super(ConnectivityStatus.unknown);

  void setOnline() => state = ConnectivityStatus.online;

  void setOffline() => state = ConnectivityStatus.offline;

  void setUnknown() => state = ConnectivityStatus.unknown;
}

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityStatus>(
      (ref) => ConnectivityNotifier(),
    );
