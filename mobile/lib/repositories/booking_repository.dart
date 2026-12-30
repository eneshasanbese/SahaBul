import '../models/json_time.dart';
import '../models/payment_card.dart';
import '../models/payment_result.dart';
import '../models/slot_hold.dart';
import '../services/api_client.dart';

/// Oyuncunun saat ayırması, ödemesi ve rezervasyonları (`/api/bookings`).
class BookingRepository {
  const BookingRepository(this._api);

  static const _path = '/api/bookings';

  final ApiClient _api;

  /// Saati ödeme için ayırır; oyuncunun önceki ayırması boşalır (FR-28).
  Future<SlotHold> hold(int pitchId, DateTime startsAt) async => SlotHold.fromJson(
    await _api.post(_path, body: {'pitchId': pitchId, 'startsAt': writeTime(startsAt)}),
  );

  /// Ayrılan saati boşaltır.
  Future<void> release(int bookingId) => _api.delete('$_path/$bookingId/hold');

  /// [requestId] her denemede yenidir; aynısı gelirse ikinci ödeme alınmaz (FR-35).
  Future<PaymentResult> pay(int bookingId, String requestId, PaymentCard card) async =>
      PaymentResult.fromJson(
        await _api.post('$_path/$bookingId/payments', body: card.toJson(requestId)),
      );

  /// Cevabı gelmeyen denemenin sonucu; ödeme hiç denenmediyse `NOT_FOUND` (FR-38).
  Future<PaymentResult> paymentResult(int bookingId, String requestId) async =>
      PaymentResult.fromJson(await _api.get('$_path/$bookingId/payments/$requestId'));
}
