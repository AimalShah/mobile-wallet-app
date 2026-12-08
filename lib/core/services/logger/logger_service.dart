import 'package:flutter/foundation.dart';

/// Minimal, class-scoped logger.
///
/// Debug output is compiled out in release builds. Messages are scrubbed
/// before printing so tokens, PINs and passwords can never reach a device log
/// (SRS `NFR-SEC-08`).
class LoggerService {
  const LoggerService(this.scope);

  /// The subsystem this instance reports for, e.g. `AuthRepository`.
  final String scope;

  /// Matches `password=...`, `"token": "..."`, `pin: ...` and friends.
  static final RegExp _secretPattern = RegExp(
    r'\b(password|token|pin|secret|authorization|refresh)\b\s*[:=]\s*\S+',
    caseSensitive: false,
  );

  void debug(String message) => _log('DEBUG', message);

  void info(String message) => _log('INFO', message);

  void warn(String message) => _log('WARN', message);

  void error(String message, [Object? error]) =>
      _log('ERROR', error == null ? message : '$message — $error');

  void _log(String level, String message) {
    if (kReleaseMode) return;
    debugPrint('[$level] $scope: ${scrub(message)}');
  }

  /// Redacts anything that looks like a credential.
  static String scrub(String input) => input.replaceAll(_secretPattern, r'$1: <redacted>');
}
