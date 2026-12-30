import '../models/page_result.dart';
import '../models/user_summary.dart';
import '../services/api_client.dart';

/// Yöneticinin kullanıcı listesi, askıya alma ve yeniden açma (FR-61).
class UserAdminRepository {
  const UserAdminRepository(this._api);

  static const _path = '/api/admin/users';
  static const _pageSize = 20;

  final ApiClient _api;

  Future<PageResult<UserSummary>> list(String search, int page) async => PageResult.fromJson(
    await _api.get(
      _path,
      query: {if (search.isNotEmpty) 'search': search, 'page': page, 'size': _pageSize},
    ),
    UserSummary.fromJson,
  );

  /// Kullanıcının işlemden sonraki hâlini döndürür.
  Future<UserSummary> suspend(int id) async =>
      UserSummary.fromJson(await _api.post('$_path/$id/suspend'));

  /// Kullanıcının işlemden sonraki hâlini döndürür.
  Future<UserSummary> reactivate(int id) async =>
      UserSummary.fromJson(await _api.post('$_path/$id/reactivate'));
}
