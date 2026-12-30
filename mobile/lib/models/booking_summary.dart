import '../core/errors/app_error.dart';
import 'ad.dart';
import 'json_time.dart';
import 'session_user.dart';

/// Rezervasyonlarım'ın sekmeleri.
enum BookingTab {
  upcoming('UPCOMING'),
  past('PAST'),
  cancelled('CANCELLED');

  const BookingTab(this.code);

  /// Backend'deki adı.
  final String code;
}

/// Oyuncunun listesindeki rezervasyon; backend'in `BookingCardResponse` cevabı.
class BookingSummary {
  const BookingSummary({
    required this.id,
    required this.businessName,
    required this.pitchName,
    required this.districtName,
    required this.startsAt,
    required this.price,
    required this.cancelledBy,
    required this.rating,
    required this.reviewable,
    required this.adStatus,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BookingSummary.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'districtName': final String districtName,
      'startsAt': final String startsAt,
      'price': final num price,
      'cancelledByRole': final String? cancelledByRole,
      'rating': final int? rating,
      'reviewable': final bool reviewable,
      'adStatus': final String? adStatus,
    } =>
      BookingSummary(
        id: id,
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        startsAt: readTime(startsAt),
        price: price,
        cancelledBy: cancelledByRole == null ? null : UserRole.fromCode(cancelledByRole),
        rating: rating,
        reviewable: reviewable,
        adStatus: adStatus == null ? null : AdStatus.fromCode(adStatus),
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final String businessName;
  final String pitchName;
  final String districtName;
  final DateTime startsAt;
  final num price;

  /// İptal edilmediyse `null`.
  final UserRole? cancelledBy;

  /// Oyuncunun verdiği puan; değerlendirmediyse veya yorumu kaldırıldıysa `null`.
  final int? rating;

  /// Oyuncunun değerlendirme hakkı var (FR-45).
  final bool reviewable;

  /// Gelecek maçın açık veya dolmuş ilanının durumu; yoksa `null`.
  final AdStatus? adStatus;
}
