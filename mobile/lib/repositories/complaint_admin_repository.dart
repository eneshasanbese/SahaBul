import '../core/errors/app_error.dart';
import '../models/complaint.dart';
import '../models/page_result.dart';
import '../services/api_client.dart';

/// Yöneticinin şikâyet listesi ve kararları (`/api/admin/complaints`).
class ComplaintAdminRepository {
  const ComplaintAdminRepository(this._api);

  /// Başka bir yönetici şikâyeti önce sonuçlandırdı.
  static const alreadyResolved = 'COMPLAINT_ALREADY_RESOLVED';

  static const _path = '/api/admin/complaints';
  static const _pageSize = 20;

  final ApiClient _api;

  /// [type] `null` ise bütün türler gelir.
  Future<PageResult<ComplaintSummary>> list(
    ComplaintStatus status,
    ComplaintType? type,
    int page,
  ) async => PageResult.fromJson(
    await _api.get(
      _path,
      query: {'status': status.code, 'type': ?type?.code, 'page': page, 'size': _pageSize},
    ),
    ComplaintSummary.fromJson,
  );

  Future<int> pendingCount() async => switch (await _api.get('$_path/pending-count')) {
    {'count': final int count} => count,
    _ => throw const ServerError(),
  };

  Future<ComplaintDetail> detail(int id) async =>
      ComplaintDetail.fromJson(await _api.get('$_path/$id'));

  /// Yalnız bu şikâyeti kapatır; içerik yerinde kalır.
  Future<void> reject(int id) => _api.post('$_path/$id/reject');

  /// İçeriği kaldırır; bununla kapanan bütün şikâyetlerin kimliklerini döndürür.
  Future<Set<int>> removeContent(int id) async =>
      switch (await _api.post('$_path/$id/remove-content')) {
        {'closedComplaintIds': final List<dynamic> ids} when ids.every((id) => id is int) => {
          ...ids.cast<int>(),
        },
        _ => throw const ServerError(),
      };
}
