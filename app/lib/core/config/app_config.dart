import 'package:flutter/foundation.dart';

// Build-time configuration. No `.env`, no runtime file read.
abstract final class AppConfig {
  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// An explicit `--dart-define` always wins.
  ///
  /// With no define, a debug/profile build talks to the local API, so
  /// `flutter run -d chrome` needs no flag. A release build returns empty,
  /// which means "same origin" — the production bundle behind Caddy.
  ///
  /// An Android emulator runs its own network namespace: `localhost` there is
  /// the emulator, not this machine. `10.0.2.2` is the emulator's alias for the
  /// host loopback. A physical device needs the host's LAN address instead:
  /// `flutter run --dart-define=API_BASE_URL=http://192.168.x.x:3000`.
  static String get apiBaseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (kReleaseMode) return '';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  /// The API stores image paths as `/uploads/...`, root-relative.
  /// In development that path belongs to the API origin, not to Flutter's.
  static String resolveUrl(String path) =>
      path.startsWith('http') ? path : '$apiBaseUrl$path';
}