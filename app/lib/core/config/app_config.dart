import 'package:flutter/foundation.dart';

// Build-time configuration. No `.env`, no runtime file read.
abstract final class AppConfig {
  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// An explicit `--dart-define` always wins.
  ///
  /// With no define, a debug/profile build talks to the local API, so
  /// `flutter run -d chrome` needs no flag. A release build returns empty,
  /// which means "same origin" — the production bundle behind Caddy.
  static String get apiBaseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    return kReleaseMode ? '' : 'http://localhost:3000';
  }

  /// The API stores image paths as `/uploads/...`, root-relative.
  /// In development that path belongs to the API origin, not to Flutter's.
  static String resolveUrl(String path) =>
      path.startsWith('http') ? path : '$apiBaseUrl$path';
}