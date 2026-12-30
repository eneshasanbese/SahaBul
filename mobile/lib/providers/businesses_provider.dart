import '../core/errors/app_error.dart';
import '../core/paged_provider.dart';
import '../models/business.dart';
import '../models/business_summary.dart';
import '../models/page_result.dart';
import '../repositories/business_admin_repository.dart';

/// İşletmeler'in bir sekmesi: başvurusu [status] durumunda olan işletmeler.
class BusinessesProvider extends PagedProvider<BusinessSummary> {
  BusinessesProvider(this._businesses, this.status);

  final BusinessAdminRepository _businesses;
  final BusinessStatus status;
  String _search = '';

  bool get searching => _search.isNotEmpty;

  @override
  Future<PageResult<BusinessSummary>> fetchPage(int page) =>
      _businesses.list(status, _search, page);

  @override
  Object idOf(BusinessSummary item) => item.id;

  /// Adında [text] geçenleri yükler; arama değişmediyse istek göndermez.
  void search(String text) {
    final search = text.trim();
    if (search == _search) return;
    _search = search;
    load();
  }

  /// Başvuruyu onaylar; başkası önce sonuçlandırdıysa `false` döndürür.
  Future<bool> approve(int id) => _decide(id, () => _businesses.approve(id));

  /// Başvuruyu reddeder; başkası önce sonuçlandırdıysa `false` döndürür.
  Future<bool> reject(int id, String reason) => _decide(id, () => _businesses.reject(id, reason));

  Future<bool> _decide(int id, Future<void> Function() request) async {
    var accepted = true;
    try {
      await request();
    } on ApiError catch (error) {
      if (error.code != 'APPLICATION_ALREADY_DECIDED') rethrow;
      accepted = false;
    }
    // Yenilenen liste beklenmez; kart hemen kalkar.
    remove(id);
    return accepted;
  }
}
