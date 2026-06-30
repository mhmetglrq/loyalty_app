import 'package:flutter/material.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Add to MaterialApp.navigatorObservers to log route transitions.
///
///   navigatorObservers: [TalkerRouteObserver(AppLogger.talker)],
class TalkerRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  TalkerRouteObserver(this._talker);
  final Talker _talker;

  @override
  void didPush(Route route, Route? previousRoute) {
    _talker.info('Navigation → ${route.settings.name ?? route.runtimeType}');
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _talker.info(
      'Navigation ← ${previousRoute?.settings.name ?? previousRoute?.runtimeType}',
    );
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _talker.info(
      'Navigation ↔ ${newRoute?.settings.name ?? newRoute?.runtimeType}',
    );
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
