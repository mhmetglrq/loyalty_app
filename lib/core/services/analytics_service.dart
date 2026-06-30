import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsService {
  const AnalyticsService();

  void trackEvent(
    String name, {
    Map<String, Object?> properties = const <String, Object?>{},
  }) {
    if (kDebugMode) {
      debugPrint(
        'Analytics event: $name ${properties.isEmpty ? '' : properties}',
      );
    }
  }

  void trackScreen(
    String screenName, {
    Map<String, Object?> properties = const <String, Object?>{},
  }) {
    if (kDebugMode) {
      debugPrint(
        'Analytics screen: $screenName ${properties.isEmpty ? '' : properties}',
      );
    }
  }

  void setUserId(String? userId) {
    if (kDebugMode) {
      debugPrint('Analytics user: ${userId ?? 'anonymous'}');
    }
  }

  void clearUser() {
    if (kDebugMode) {
      debugPrint('Analytics user cleared');
    }
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => const AnalyticsService(),
);
