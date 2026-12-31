import 'dart:developer';

import 'package:flutter/foundation.dart';

/// Log levels supported by [AppLogger].
enum AppLogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
  wtf, // What a Terrible Failure
}

/// Minimal, dependency-free logger for Moviq.
///
/// Usage:
///   AppLogger.d('User logged in', tag: 'Auth');
///   AppLogger.e('Failed to load shipments', error: e, tag: 'Shipments');
///
/// Set [AppLogger.enabled] to false to disable all logging (e.g. in release).
class AppLogger {
  static bool _enabled = kDebugMode;

  /// Enable or disable all logging. Defaults to `true` in debug builds.
  static set enabled(bool value) => _enabled = value;

  /// Current log level threshold. Messages below this level are ignored.
  static AppLogLevel level = AppLogLevel.verbose;

  /// Prefix prepended to every log line (useful for build flavors).
  static String prefix = '';

  /// Log a message at [AppLogLevel.verbose].
  static void v(String message, {String tag = 'Moviq'}) =>
      _log(AppLogLevel.verbose, message, tag: tag);

  /// Log a message at [AppLogLevel.debug].
  static void d(String message, {String tag = 'Moviq'}) =>
      _log(AppLogLevel.debug, message, tag: tag);

  /// Log a message at [AppLogLevel.info].
  static void i(String message, {String tag = 'Moviq'}) =>
      _log(AppLogLevel.info, message, tag: tag);

  /// Log a message at [AppLogLevel.warning].
  static void w(String message, {String tag = 'Moviq'}) =>
      _log(AppLogLevel.warning, message, tag: tag);

  /// Log an error at [AppLogLevel.error].
  static void e(String message, {Object? error, StackTrace? stackTrace, String tag = 'Moviq'}) {
    _log(AppLogLevel.error, message, tag: tag);
    if (error != null) log(error.toString(), name: tag, error: error, stackTrace: stackTrace);
  }

  /// Log a critical failure at [AppLogLevel.wtf].
  static void wtf(String message, {Object? error, StackTrace? stackTrace, String tag = 'Moviq'}) {
    _log(AppLogLevel.wtf, message, tag: tag);
    if (error != null) log(message, name: tag, error: error, stackTrace: stackTrace);
  }

  static void _log(AppLogLevel level, String message, {required String tag}) {
    if (!_enabled) return;

    final levelIndex = AppLogLevel.values.indexOf(level);
    final thresholdIndex = AppLogLevel.values.indexOf(AppLogger.level);
    if (levelIndex < thresholdIndex) return;

    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.'
        '${now.millisecond.toString().padLeft(3, '0')}';

    final levelText = _levelName(level);
    final prefixText = prefix.isNotEmpty ? '[$prefix] ' : '';
    final tagText = tag.toUpperCase().padRight(12);

    print('[$time] $levelText $prefixText$tagText $message');
  }

  static String _levelName(AppLogLevel level) {
    switch (level) {
      case AppLogLevel.verbose:
        return 'VERBOSE';
      case AppLogLevel.debug:
        return 'DEBUG  ';
      case AppLogLevel.info:
        return 'INFO   ';
      case AppLogLevel.warning:
        return 'WARN   ';
      case AppLogLevel.error:
        return 'ERROR  ';
      case AppLogLevel.wtf:
        return 'WTF    ';
    }
  }
}
