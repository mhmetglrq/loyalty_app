import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Singleton app logger. Initialize once in main(), then use anywhere.
///
/// Usage:
///   AppLogger.i('User logged in');
///   AppLogger.e('Network error', error: e, stackTrace: st);
class AppLogger {
  AppLogger._();

  static late final Talker _talker;
  static bool _initialized = false;

  static void init({TalkerSettings? settings}) {
    if (_initialized) return;
    _talker = TalkerFlutter.init(
      settings:
          settings ??
          TalkerSettings(
            enabled: true,
            useConsoleLogs: kDebugMode,
            maxHistoryItems: 200,
          ),
    );
    _initialized = true;
  }

  static Talker get talker {
    assert(_initialized, 'AppLogger.init() must be called before use');
    return _talker;
  }

  static void d(String message, {Object? error, StackTrace? stackTrace}) =>
      _talker.debug(message, error, stackTrace);

  static void i(String message, {Object? error, StackTrace? stackTrace}) =>
      _talker.info(message, error, stackTrace);

  static void w(String message, {Object? error, StackTrace? stackTrace}) =>
      _talker.warning(message, error, stackTrace);

  static void e(String message, {Object? error, StackTrace? stackTrace}) =>
      _talker.error(message, error, stackTrace);

  static void critical(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => _talker.critical(message, error, stackTrace);

  /// Logs an exception without re-throwing it.
  static void handle(Object error, StackTrace stackTrace, [String? label]) =>
      _talker.handle(error, stackTrace, label);
}
