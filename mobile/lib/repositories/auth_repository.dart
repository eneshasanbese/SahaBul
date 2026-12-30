import '../core/errors/app_error.dart';
import '../models/registration_form.dart';
import '../models/session_user.dart';
import '../services/api_client.dart';

/// Backend'in açtığı oturum: güvenli depoda saklanacak anahtar ve kişi.
typedef OpenedSession = ({String token, SessionUser user});

/// Kayıt, giriş, çıkış ve parola sıfırlama (`/api/auth`).
class AuthRepository {
  const AuthRepository(this._api);

  static const _path = '/api/auth';

  final ApiClient _api;

  /// Yeni kod istenebilmesine kalan saniyeyi döndürür. Yeni kod da bununla istenir.
  Future<int> register(RegistrationForm form) async =>
      switch (await _api.post('$_path/register', body: form.toJson())) {
        {'resendAfterSeconds': final int seconds} => seconds,
        _ => throw const ServerError(),
      };

  Future<OpenedSession> verifyRegistration(String email, String code, String password) async =>
      readSession(
        await _api.post(
          '$_path/register/verify',
          body: {'email': email, 'code': code, 'password': password},
        ),
      );

  Future<OpenedSession> login(String email, String password) async =>
      readSession(await _api.post('$_path/login', body: {'email': email, 'password': password}));

  Future<void> logout() => _api.post('$_path/logout');

  Future<void> requestReset(String email) =>
      _api.post('$_path/password-reset', body: {'email': email});

  Future<void> verifyReset(String email, String code) =>
      _api.post('$_path/password-reset/verify', body: {'email': email, 'code': code});

  Future<void> confirmReset(String email, String code, String password) => _api.post(
    '$_path/password-reset/confirm',
    body: {'email': email, 'code': code, 'password': password},
  );

  /// Beklenmeyen veride [ServerError] fırlatır.
  static OpenedSession readSession(dynamic json) => switch (json) {
    {'token': final String token, 'account': final account} => (
      token: token,
      user: SessionUser.fromJson(account),
    ),
    _ => throw const ServerError(),
  };
}
