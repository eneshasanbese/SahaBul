import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';
import '../models/session_user.dart';
import '../services/secure_store.dart';

/// Uygulama açılırken saklanan oturumun denetlenmesi.
sealed class StartState {
  const StartState();
}

class Starting extends StartState {
  const Starting();
}

/// Kişi öğrenilemedi; anahtar durur, yeniden denenebilir.
class StartFailed extends StartState {
  const StartFailed(this.error);

  final AppError error;
}

/// Oturumun olup olmadığı belli.
class Started extends StartState {
  const Started();
}

/// Uygulamanın oturumu. [user] yoksa kişi girişsizdir.
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._store);

  final SecureStore _store;
  String? _token;
  SessionUser? _user;
  bool _expired = false;
  String? _returnTo;
  StartState _startState = const Starting();

  String? get token => _token;
  SessionUser? get user => _user;

  StartState get startState => _startState;

  /// Son oturum çıkışla değil, backend kapattığı için mi bitti.
  bool get expired => _expired;

  /// Saklanan anahtarla oturumu yeniden açar; kişiyi [loadUser] ister (FR-06).
  Future<void> start(Future<SessionUser> Function() loadUser) async {
    // İlk çağrı ağaç kurulurken gelir; o sırada haber vermek Flutter'da hatadır.
    if (_startState is! Starting) _changeStart(const Starting());
    _token = await _store.readToken();
    if (_token == null) return _changeStart(const Started());

    try {
      _user = await loadUser();
      _changeStart(const Started());
    } on ApiError catch (error) {
      // 401'de anahtarı `ApiClient` `expire` ile sildi.
      _changeStart(error.status == HttpStatus.unauthorized ? const Started() : StartFailed(error));
    } on AppError catch (error) {
      _changeStart(StartFailed(error));
    }
  }

  /// [returnTo] verilirse girişten sonra ilk ekranın üstünde o adres açılır.
  Future<void> open(String token, SessionUser user, {String? returnTo}) async {
    await _store.writeToken(token);
    _token = token;
    _user = user;
    _expired = false;
    _returnTo = returnTo;
    notifyListeners();
  }

  void updateUser(SessionUser user) {
    if (_user == null || _user == user) return;
    _user = user;
    notifyListeners();
  }

  Future<void> close() => _end(expired: false);

  /// [token] ile gönderilen istek 401 aldı. Bu arada başka oturum açıldıysa
  /// o oturum kapanmaz.
  Future<void> expire(String token) async {
    if (token != _token) return;
    await _end(expired: true);
  }

  /// [expired] değerini bir kez verir; Giriş ekranı nedenini yazmak için okur.
  bool takeExpired() {
    final expired = _expired;
    _expired = false;
    return expired;
  }

  /// Girişten sonra açılacak adresi bir kez verir; yönlendirici kullanır.
  String? takeReturnTo() {
    final location = _returnTo;
    _returnTo = null;
    return location;
  }

  void _changeStart(StartState state) {
    _startState = state;
    notifyListeners();
  }

  Future<void> _end({required bool expired}) async {
    _token = null;
    _user = null;
    _expired = expired;
    notifyListeners();
    await _store.deleteToken();
  }
}
