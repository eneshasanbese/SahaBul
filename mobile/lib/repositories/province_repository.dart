import '../models/province.dart';
import '../services/api_client.dart';

/// İl ve ilçe listesi; değişmediği için bir kez istenip bellekte tutulur.
class ProvinceRepository {
  ProvinceRepository(this._api);

  final ApiClient _api;
  List<Province>? _provinces;

  /// İller Türk alfabesi sırasıyladır. İstek düşerse sonraki çağrı yeniden ister.
  Future<List<Province>> all() async =>
      _provinces ??= Province.listFromJson(await _api.get('/api/provinces'));
}
