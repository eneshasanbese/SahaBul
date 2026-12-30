import '../models/business.dart';
import '../services/api_client.dart';

/// Sahibin kendi işletmesi (`/api/business`).
class BusinessRepository {
  const BusinessRepository(this._api);

  static const _path = '/api/business';

  final ApiClient _api;

  /// Başvuru hiç gönderilmediyse backend gövdesiz cevap verir.
  Future<Business> get() async {
    final json = await _api.get(_path);
    return json == null ? Business.none : Business.fromJson(json);
  }

  /// İlk başvuruyu veya reddedilenin düzeltilmişini gönderir.
  Future<Business> apply(BusinessInfo info) async => Business.fromJson(
    await _api.put(
      '$_path/application',
      body: {..._editableFields(info), 'taxNumber': info.taxNumber},
    ),
  );

  /// Onaylı işletmenin bilgilerini değiştirir; vergi numarası değişmez (FR-68).
  Future<Business> update(BusinessInfo info) async =>
      Business.fromJson(await _api.put(_path, body: _editableFields(info)));

  Map<String, Object?> _editableFields(BusinessInfo info) => {
    'name': info.name,
    'phone': info.phone,
    'districtId': info.district?.id,
    'address': info.address,
  };
}
