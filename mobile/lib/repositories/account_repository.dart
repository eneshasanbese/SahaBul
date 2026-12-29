import '../models/session_user.dart';
import '../services/api_client.dart';

/// Oturumu açık kişinin kendi bilgileri (`/api/account`).
class AccountRepository {
  const AccountRepository(this._api);

  static const _path = '/api/account';

  final ApiClient _api;

  Future<SessionUser> get() async => SessionUser.fromJson(await _api.get(_path));

  Future<SessionUser> changeName(String fullName) async =>
      SessionUser.fromJson(await _api.put('$_path/name', body: {'fullName': fullName}));

  /// [phone] "+90" ile başlar.
  Future<SessionUser> changePhone(String phone) async =>
      SessionUser.fromJson(await _api.put('$_path/phone', body: {'phone': phone}));

  Future<void> changePassword(String currentPassword, String newPassword) => _api.put(
    '$_path/password',
    body: {'currentPassword': currentPassword, 'newPassword': newPassword},
  );
}
