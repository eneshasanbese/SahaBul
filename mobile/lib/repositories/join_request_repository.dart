import '../models/join_request_summary.dart';
import '../models/page_result.dart';
import '../services/api_client.dart';

/// Oyuncunun katılma istekleri (`/api/join-requests`).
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
}
