import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../models/business.dart';
import '../repositories/business_repository.dart';
import 'session_provider.dart';

/// İşletmem: sahibin başvurusu veya onaylı işletmesi.
class BusinessProvider extends LoadProvider<Business> {
  BusinessProvider(this._businesses, this._session);

  final BusinessRepository _businesses;
  final SessionProvider _session;

  /// Başvuru onaylanmışsa oturuma işler; yönlendirici sahibin ekranlarını açar.
  @override
  Future<Business> fetch() async {
    final token = _session.token;
    final business = await _businesses.get();
    final user = _session.user;
    if (business.status == BusinessStatus.approved && user != null && token == _session.token) {
      _session.updateUser(user.approved());
    }
    return business;
  }

  /// Başvuruyu gönderir. Başka telefondan gönderildiyse son hâlini yükler (FR-12).
  Future<void> apply(BusinessInfo info) async {
    try {
      setData(await _businesses.apply(info));
    } on ApiError catch (error) {
      if (error.code != 'APPLICATION_NOT_EDITABLE') rethrow;
      await load();
    }
  }

  /// Onaylı işletmenin bilgilerini kaydeder.
  Future<void> update(BusinessInfo info) async => setData(await _businesses.update(info));
}
