import '../core/paged_provider.dart';
import '../models/ad.dart';
import '../models/ad_filter.dart';
import '../models/join_request_summary.dart';
import '../models/page_result.dart';
import '../repositories/ad_repository.dart';
import '../repositories/join_request_repository.dart';

/// Tüm ilanlar sekmesi: filtreye uyan açık ilanlar (FR-50).
class AdSearchProvider extends PagedProvider<AdSummary> {
  AdSearchProvider(this._ads);

  final AdRepository _ads;
  AdFilter _filter = const AdFilter();

  AdFilter get filter => _filter;

  @override
  Future<PageResult<AdSummary>> fetchPage(int page) => _ads.search(_filter, page);

  @override
  Object idOf(AdSummary item) => item.id;

  void apply(AdFilter filter) {
    _filter = filter;
    load();
  }
}

/// İlanlarım sekmesi (FR-73).
class MyAdsProvider extends PagedProvider<AdSummary> {
  MyAdsProvider(this._ads);

  final AdRepository _ads;

  @override
  Future<PageResult<AdSummary>> fetchPage(int page) => _ads.mine(page);

  @override
  Object idOf(AdSummary item) => item.id;
}

/// İsteklerim sekmesi (FR-73).
class MyRequestsProvider extends PagedProvider<JoinRequestSummary> {
  MyRequestsProvider(this._requests);

  final JoinRequestRepository _requests;

  @override
  Future<PageResult<JoinRequestSummary>> fetchPage(int page) => _requests.mine(page);

  @override
  Object idOf(JoinRequestSummary item) => item.id;
}
