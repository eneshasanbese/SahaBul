import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../models/booking_detail.dart';
import '../repositories/booking_repository.dart';

/// Tek rezervasyon, iptali ve değerlendirmesi.
class BookingDetailProvider extends LoadProvider<BookingDetail> {
  BookingDetailProvider(this._bookings, this._id);

  final BookingRepository _bookings;
  final int _id;

  @override
  Future<BookingDetail> fetch() => _bookings.detail(_id);

  /// Rezervasyonu iptal eder. Oyuncu gerekçe yazmaz; işletme ve yönetici yazar.
  Future<void> cancelBooking({String? reason}) => _change(
    () => reason == null ? _bookings.cancel(_id) : _bookings.staffCancel(_id, reason),
    alreadyDone: 'BOOKING_ALREADY_CANCELLED',
  );

  /// Oynanan maça puan ve yorum yazar (FR-45).
  Future<void> review(int rating, String comment) =>
      _change(() => _bookings.review(_id, rating, comment), alreadyDone: 'ALREADY_REVIEWED');

  /// Dönen rezervasyonu yazar. İşlem önceden yapılmışsa ([alreadyDone]) son hâlini okur
  /// ve başarılı sayar.
  Future<void> _change(
    Future<BookingDetail> Function() request, {
    required String alreadyDone,
  }) async {
    BookingDetail booking;
    try {
      booking = await request();
    } on ApiError catch (error) {
      if (!error.hasCode(alreadyDone)) rethrow;
      booking = await fetch();
    }
    setData(booking);
  }
}
