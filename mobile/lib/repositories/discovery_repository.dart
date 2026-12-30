import '../models/day_slots.dart';
import '../models/json_time.dart';
import '../models/page_result.dart';
import '../models/pitch_card_data.dart';
import '../models/pitch_filter.dart';
import '../models/pitch_page.dart';
import '../services/api_client.dart';

/// Oyuncuya ve girişsiz kişiye açık sahalar (`/api/pitches`).
class DiscoveryRepository {
  const DiscoveryRepository(this._api);

  static const _path = '/api/pitches';
  static const _pageSize = 20;

  final ApiClient _api;

  Future<PageResult<PitchCardData>> search(String search, PitchFilter filter, int page) async =>
      PageResult.fromJson(
        await _api.get(
          _path,
          query: {
            if (search.isNotEmpty) 'search': search,
            ...filter.query,
            'page': page,
            'size': _pageSize,
          },
        ),
        PitchCardData.fromJson,
      );

  Future<PitchPage> pitch(int id) async => PitchPage.fromJson(await _api.get('$_path/$id'));

  /// [date] `null` ise bugün; bugünü backend belirler.
  Future<DaySlots> slots(int pitchId, DateTime? date) async => DaySlots.fromJson(
    await _api.get('$_path/$pitchId/slots', query: {if (date != null) 'date': writeDate(date)}),
  );
}
