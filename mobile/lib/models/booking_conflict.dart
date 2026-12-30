import '../core/errors/app_error.dart';
import 'json_time.dart';

/// Sahadaki bir işlemi engelleyen, gelecekteki kayıt (FR-21).
class BookingConflict {
  const BookingConflict._({
    required this.bookingId,
    required this.startsAt,
    required this.byPhone,
    required this.customerName,
    required this.price,
    required this.holdExpiresAt,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BookingConflict.fromJson(dynamic json) {
    if (json
        case {
          'bookingId': final int bookingId,
          'status': final String status,
          'source': final String source,
          'startsAt': final String startsAt,
          'customerName': final String? customerName,
          'price': final num price,
          'holdExpiresAt': final String? holdExpiresAt,
        }
        when status == 'HELD' ? holdExpiresAt != null : customerName != null) {
      return BookingConflict._(
        bookingId: bookingId,
        startsAt: readTime(startsAt),
        byPhone: source == 'PHONE',
        customerName: customerName ?? '',
        price: price,
        holdExpiresAt: status == 'HELD' ? readTime(holdExpiresAt!) : null,
      );
    }
    throw const ServerError();
  }

  /// Hata cevabındaki `conflicts` listesi, saat sırasıyla.
  static List<BookingConflict> listOf(ApiError error) => switch (error.body['conflicts']) {
    final List<dynamic> conflicts => [
      for (final conflict in conflicts) BookingConflict.fromJson(conflict),
    ],
    _ => throw const ServerError(),
  };

  final int bookingId;
  final DateTime startsAt;

  /// Telefonla alınan rezervasyon; değilse uygulamadan alınmıştır.
  final bool byPhone;

  /// Ödeme bekleyen kayıtta boştur.
  final String customerName;
  final num price;

  /// Ödeme bekleyen saatin boşalacağı an; rezervasyonda `null`.
  final DateTime? holdExpiresAt;
}
