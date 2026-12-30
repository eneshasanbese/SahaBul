import '../models/json_time.dart';
import '../models/slot_hold.dart';
import '../services/api_client.dart';

/// Oyuncunun saat ayırması ve rezervasyonları (`/api/bookings`).
class BookingRepository {
  const BookingRepository(this._api);

  static const _path = '/api/bookings';

  final ApiClient _api;

  /// Saati ödeme için ayırır; oyuncunun önceki ayırması boşalır (FR-28).
  Future<SlotHold> hold(int pitchId, DateTime startsAt) async => SlotHold.fromJson(
    await _api.post(_path, body: {'pitchId': pitchId, 'startsAt': writeTime(startsAt)}),
  );
}
