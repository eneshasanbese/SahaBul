import '../models/page_result.dart';
import '../models/pitch_card_data.dart';
import '../services/api_client.dart';

/// Oyuncunun favori sahaları (`/api/favorites`).
class FavoriteRepository {
  const FavoriteRepository(this._api);

  static const _path = '/api/favorites';
  static const _pageSize = 20;

  final ApiClient _api;

  Future<PageResult<PitchCardData>> list(int page) async => PageResult.fromJson(
    await _api.get(_path, query: {'page': page, 'size': _pageSize}),
    PitchCardData.fromJson,
  );

  /// Zaten favori olan sahada da başarılıdır; yeniden denemek güvenlidir.
  Future<void> add(int pitchId) => _api.put('$_path/$pitchId');

  /// Favorilerde olmayan sahada da başarılıdır; yeniden denemek güvenlidir.
  Future<void> remove(int pitchId) => _api.delete('$_path/$pitchId');
}
