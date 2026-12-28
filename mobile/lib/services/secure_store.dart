import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Oturum anahtarını ve tema seçimini telefonun güvenli deposunda tutar.
///
/// Depo hata verirse uygulama durmaz: okuma `null` döner, yazma ve silme atlanır.
class SecureStore {
  const SecureStore();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'session_token';
  static const _themeKey = 'theme_mode';

  Future<String?> readToken() => _ignoreFailure(() => _storage.read(key: _tokenKey));

  Future<void> writeToken(String token) =>
      _ignoreFailure(() => _storage.write(key: _tokenKey, value: token));

  Future<void> deleteToken() => _ignoreFailure(() => _storage.delete(key: _tokenKey));

  Future<String?> readTheme() => _ignoreFailure(() => _storage.read(key: _themeKey));

  Future<void> writeTheme(String mode) =>
      _ignoreFailure(() => _storage.write(key: _themeKey, value: mode));

  Future<T?> _ignoreFailure<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } on PlatformException {
      return null;
    }
  }
}
