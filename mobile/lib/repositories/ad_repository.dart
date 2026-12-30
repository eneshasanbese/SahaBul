import '../core/errors/app_error.dart';
import '../models/ad.dart';
import '../models/ad_detail.dart';
import '../models/ad_filter.dart';
import '../models/page_result.dart';
import '../services/api_client.dart';

/// Oyuncu ilanları (`/api/ads`).
class AdRepository {
  const AdRepository(this._api);

  static const _path = '/api/ads';
  static const _pageSize = 20;

  final ApiClient _api;

  /// Başkalarının açık ilanları (FR-50).
  Future<PageResult<AdSummary>> search(AdFilter filter, int page) => _list(_path, page, filter);

  /// Oyuncunun açtığı ilanlar (FR-73).
  Future<PageResult<AdSummary>> mine(int page) => _list('$_path/mine', page);

  Future<PageResult<AdSummary>> _list(
    String path,
    int page, [
    AdFilter filter = const AdFilter(),
  ]) async => PageResult.fromJson(
    await _api.get(path, query: {...filter.query, 'page': page, 'size': _pageSize}),
    AdSummary.fromJson,
  );

  Future<AdDetail> detail(int id) async => AdDetail.fromJson(await _api.get('$_path/$id'));

  /// Oyuncu kendi ilanını kapatır (FR-55).
  Future<AdDetail> close(int id) async => AdDetail.fromJson(await _api.post('$_path/$id/close'));

  /// Rezervasyona ilan açar ve ilanın kimliğini döndürür (FR-48).
  Future<int> open(int bookingId, List<NewAdPosition> positions, String? note) async {
    final ad = await _api.post(
      _path,
      body: {
        'bookingId': bookingId,
        'note': note,
        'positions': [
          for (final row in positions)
            {
              'position': row.position.code,
              'level': row.level.code,
              'neededCount': row.neededCount,
              'feePerPerson': row.feePerPerson,
            },
        ],
      },
    );
    return switch (ad) {
      {'id': final int id} => id,
      _ => throw const ServerError(),
    };
  }
}
