import '../models/booking_detail.dart';
import '../models/booking_summary.dart';
import '../models/json_time.dart';
import '../models/page_result.dart';
import '../models/payment_card.dart';
import '../models/payment_result.dart';
import '../models/slot_hold.dart';
import '../services/api_client.dart';

/// Oyuncunun saat ayırması, ödemesi ve rezervasyonları (`/api/bookings`).
class BookingRepository {
  const BookingRepository(this._api);

  static const _path = '/api/bookings';
  static const _pageSize = 20;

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

  /// Oyuncunun rezervasyonları (FR-31).
  Future<PageResult<BookingSummary>> list(BookingTab tab, int page) async => PageResult.fromJson(
    await _api.get(_path, query: {'tab': tab.code, 'page': page, 'size': _pageSize}),
    BookingSummary.fromJson,
  );

  Future<BookingDetail> detail(int id) async =>
      BookingDetail.fromJson(await _api.get('$_path/$id'));

  /// Oyuncunun iptali; ücretin tamamı iade edilir (FR-41).
  Future<BookingDetail> cancel(int id) async =>
      BookingDetail.fromJson(await _api.post('$_path/$id/cancel'));

  /// Oyuncunun değerlendirmesi (FR-45).
  Future<BookingDetail> review(int id, int rating, String comment) async => BookingDetail.fromJson(
    await _api.post('$_path/$id/review', body: {'rating': rating, 'comment': comment}),
  );

  /// İşletmenin veya yöneticinin iptali (FR-42).
  Future<BookingDetail> staffCancel(int id, String reason) async =>
      BookingDetail.fromJson(await _api.post('$_path/$id/staff-cancel', body: {'reason': reason}));
}
