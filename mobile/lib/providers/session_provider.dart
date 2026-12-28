import 'package:flutter/foundation.dart';

import '../models/session_user.dart';
import '../services/secure_store.dart';

/// Uygulamanın oturumu. [user] yoksa kişi girişsizdir.
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._store);

  final SecureStore _store;
  String? _token;
  SessionUser? _user;
  bool _expired = false;
  String? _returnTo;

  String? get token => _token;
  SessionUser? get user => _user;

  /// Son oturum çıkışla değil, backend kapattığı için mi bitti.
  bool get expired => _expired;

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
    if (_user == null) return;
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

  /// Girişten sonra açılacak adresi bir kez verir; yönlendirici kullanır.
  String? takeReturnTo() {
    final location = _returnTo;
    _returnTo = null;
    return location;
  }

  Future<void> _end({required bool expired}) async {
    _token = null;
    _user = null;
    _expired = expired;
    notifyListeners();
    await _store.deleteToken();
  }
}
