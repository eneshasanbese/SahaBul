import '../models/ad_detail.dart';
import '../models/join_request_summary.dart';
import '../models/page_result.dart';
import '../services/api_client.dart';

/// Katılma istekleri (`/api/join-requests`). İşlemler ilanın güncel hâlini döndürür.
class JoinRequestRepository {
  const JoinRequestRepository(this._api);

  static const _path = '/api/join-requests';
  static const _pageSize = 20;

  final ApiClient _api;

  /// Oyuncunun gönderdiği istekler (FR-73).
  Future<PageResult<JoinRequestSummary>> mine(int page) async => PageResult.fromJson(
    await _api.get(_path, query: {'page': page, 'size': _pageSize}),
    JoinRequestSummary.fromJson,
  );

  /// [positionId] satırına istek gönderir (FR-51).
  Future<AdDetail> send(int adId, int positionId) async => AdDetail.fromJson(
    await _api.post('/api/ads/$adId/requests', body: {'positionId': positionId}),
  );

  /// Oyuncu cevap bekleyen isteğini geri çeker.
  Future<AdDetail> withdraw(int id) => _change(id, 'withdraw');

  /// Kabul edilmiş oyuncu maçtan vazgeçer (FR-54).
  Future<AdDetail> leave(int id) => _change(id, 'leave');

  /// İlan sahibi isteği kabul eder (FR-52).
  Future<AdDetail> accept(int id) => _change(id, 'accept');

  /// İlan sahibi isteği reddeder (FR-52).
  Future<AdDetail> reject(int id) => _change(id, 'reject');

  /// İlan sahibi, kabul ettiği oyuncuyu çıkarır (FR-72).
  Future<AdDetail> remove(int id) => _change(id, 'remove');

  Future<AdDetail> _change(int id, String action) async =>
      AdDetail.fromJson(await _api.post('$_path/$id/$action'));
}
