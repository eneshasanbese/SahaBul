import '../core/errors/app_error.dart';
import '../models/business.dart';
import '../models/business_detail.dart';
import '../models/business_summary.dart';
import '../models/page_result.dart';
import '../services/api_client.dart';

/// Yöneticinin işletme listesi ve başvuru kararları (`/api/admin/businesses`).
class BusinessAdminRepository {
  const BusinessAdminRepository(this._api);

  static const _path = '/api/admin/businesses';
  static const _pageSize = 20;

  final ApiClient _api;

  Future<PageResult<BusinessSummary>> list(BusinessStatus status, String search, int page) async =>
      PageResult.fromJson(
        await _api.get(
          _path,
          query: {
            'status': status.code,
            if (search.isNotEmpty) 'search': search,
            'page': page,
            'size': _pageSize,
          },
        ),
        BusinessSummary.fromJson,
      );

  Future<int> pendingCount() async => switch (await _api.get('$_path/pending-count')) {
    {'count': final int count} => count,
    _ => throw const ServerError(),
  };

  Future<BusinessDetail> detail(int id) async =>
      BusinessDetail.fromJson(await _api.get('$_path/$id'));

  Future<void> approve(int id) => _api.post('$_path/$id/approve');

  Future<void> reject(int id, String reason) =>
      _api.post('$_path/$id/reject', body: {'reason': reason});
}
