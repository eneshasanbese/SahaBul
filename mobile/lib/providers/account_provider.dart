import 'package:flutter/foundation.dart';

import '../core/action_state.dart';
import '../core/errors/app_error.dart';
import '../models/session_user.dart';
import '../repositories/account_repository.dart';
import '../repositories/auth_repository.dart';
import 'session_provider.dart';

/// Hesabım: kişinin bilgileri oturumda durur, burada yenilenir ve değiştirilir.
class AccountProvider extends ChangeNotifier {
  AccountProvider(this._accounts, this._auth, this._session) {
    logoutAction.addListener(notifyListeners);
  }

  final AccountRepository _accounts;
  final AuthRepository _auth;
  final SessionProvider _session;
  final logoutAction = ActionState();
  int _changes = 0;

  /// Bilgileri arkada yeniden ister; alınamazsa eskileri kalır.
  Future<void> refresh() async {
    final token = _session.token;
    final changes = _changes;
    try {
      final user = await _accounts.get();
      // Bu arada oturum veya bilgiler değiştiyse cevap eskidir.
      if (token == _session.token && changes == _changes) _session.updateUser(user);
    } on AppError {
      return;
    }
  }

  Future<void> changeName(String fullName) => _change(() => _accounts.changeName(fullName.trim()));

  /// [phone] "+90" ile başlar.
  Future<void> changePhone(String phone) => _change(() => _accounts.changePhone(phone));

  Future<void> changePassword(String currentPassword, String newPassword) =>
      _accounts.changePassword(currentPassword, newPassword);

  /// Oturum önce backend'de kapanır; kapanamazsa telefondan da silinmez (FR-06).
  Future<bool> logout() => logoutAction.run(() async {
    await _auth.logout();
    await _session.close();
  });

  Future<void> _change(Future<SessionUser> Function() request) async {
    final user = await request();
    _changes++;
    _session.updateUser(user);
  }

  @override
  void dispose() {
    logoutAction.dispose();
    super.dispose();
  }
}
