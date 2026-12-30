import '../models/calendar.dart';
import '../models/json_time.dart';
import '../services/api_client.dart';

/// İşletmenin takvimi, saat kapatma ve telefon rezervasyonu.
class CalendarRepository {
  const CalendarRepository(this._api);

  final ApiClient _api;

  /// [businessId] verilirse o işletmenin, yöneticinin gördüğü takvimidir.
  Future<CalendarData> calendar(int? businessId) async => CalendarData.fromJson(
    await _api.get(
      businessId == null ? '/api/business/calendar' : '/api/admin/businesses/$businessId/calendar',
    ),
  );

  /// [date] `null` ise bugün; bugünü backend belirler.
  Future<CalendarDay> day(int pitchId, DateTime? date) async => CalendarDay.fromJson(
    await _api.get(
      '/api/pitches/$pitchId/calendar',
      query: {if (date != null) 'date': writeDate(date)},
    ),
  );

  Future<void> close(int pitchId, DateTime startsAt, int hourCount) => _api.post(
    '${_pitch(pitchId)}/closures',
    body: {'startsAt': writeTime(startsAt), 'hourCount': hourCount},
  );

  Future<void> reopen(int pitchId, int closureId) =>
      _api.delete('${_pitch(pitchId)}/closures/$closureId');

  Future<void> addPhoneBooking(
    int pitchId,
    DateTime startsAt, {
    required String customerName,
    required String customerPhone,
  }) => _api.post(
    '${_pitch(pitchId)}/phone-bookings',
    body: {
      'startsAt': writeTime(startsAt),
      'customerName': customerName,
      'customerPhone': customerPhone,
    },
  );

  String _pitch(int id) => '/api/business/pitches/$id';
}
