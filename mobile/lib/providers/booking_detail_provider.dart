import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../models/booking_detail.dart';
import '../repositories/booking_repository.dart';

/// Tek rezervasyon ve iptali.
class BookingDetailProvider extends LoadProvider<BookingDetail> {
  BookingDetailProvider(this._bookings, this._id);

  final BookingRepository _bookings;
  final int _id;

  @override
  Future<BookingDetail> fetch() => _bookings.detail(_id);

  /// Rezervasyonu iptal eder. Oyuncu gerekçe yazmaz; işletme ve yönetici yazar.
  ///
  /// Rezervasyon önceden iptal edilmişse son hâlini okur ve başarılı sayar.
  Future<void> cancelBooking({String? reason}) async {
    BookingDetail booking;
    try {
      booking = await (reason == null ? _bookings.cancel(_id) : _bookings.staffCancel(_id, reason));
    } on ApiError catch (error) {
      if (!error.hasCode('BOOKING_ALREADY_CANCELLED')) rethrow;
      booking = await fetch();
    }
    setData(booking);
  }
}
