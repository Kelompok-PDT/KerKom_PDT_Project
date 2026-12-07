import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the admin token lives between visits.
///
/// Reads are synchronous on purpose: the router redirect cannot await.
abstract interface class TokenStorage {
  String? read();
  Future<void> write(String? token);
}

/// Default (and what tests get): forgets everything when the app closes.
class MemoryTokenStorage implements TokenStorage {
  MemoryTokenStorage([this._token]);

  String? _token;

  @override
  String? read() => _token;

  @override
  Future<void> write(String? token) async {
    _token = token;
  }
}

/// Browser localStorage on web, via shared_preferences.
class PrefsTokenStorage implements TokenStorage {
  PrefsTokenStorage(this._prefs);

  static const _key = 'admin_token';

  final SharedPreferences _prefs;

  @override
  String? read() => _prefs.getString(_key);

  @override
  Future<void> write(String? token) async {
    if (token == null) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(_key, token);
    }
  }
}

/// `main()` overrides this with [PrefsTokenStorage].
final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => MemoryTokenStorage(),
);
