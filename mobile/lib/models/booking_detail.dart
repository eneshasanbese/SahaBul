import '../core/errors/app_error.dart';
import 'ad.dart';
import 'json_time.dart';
import 'pitch_review.dart';
import 'session_user.dart';

/// Tek rezervasyon; backend'in `BookingDetailResponse` cevabı.
class BookingDetail {
  const BookingDetail({
    required this.id,
    required this.startsAt,
    required this.price,
    required this.pitchId,
    required this.businessName,
    required this.pitchName,
    required this.districtName,
    required this.provinceName,
    required this.address,
    required this.started,
    required this.ended,
    required this.cancellable,
    required this.customer,
    required this.cancellation,
    required this.refund,
    required this.reviewable,
    required this.review,
    required this.ad,
    required this.adAllowed,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BookingDetail.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'status': 'CONFIRMED' || 'CANCELLED',
      'source': 'APP' || 'PHONE',
      'startsAt': final String startsAt,
      'price': final num price,
      'pitchId': final int pitchId,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'districtName': final String districtName,
      'provinceName': final String provinceName,
      'address': final String address,
      'started': final bool started,
      'ended': final bool ended,
      'cancellable': final bool cancellable,
      'customer': final Object? customer,
      'cancellation': final Object? cancellation,
      'refund': final Object? refund,
      'reviewable': final bool reviewable,
      'review': final Object? review,
      'ad': final Object? ad,
      'adAllowed': final bool adAllowed,
    }) {
      return BookingDetail(
        id: id,
        startsAt: readTime(startsAt),
        price: price,
        pitchId: pitchId,
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        provinceName: provinceName,
        address: address,
        started: started,
        ended: ended,
        cancellable: cancellable,
        customer: customer == null
            ? null
            : BookingCustomer.fromJson(customer, byPhone: json['source'] == 'PHONE'),
        cancellation: json['status'] == 'CANCELLED'
            ? BookingCancellation.fromJson(cancellation, named: customer != null)
            : null,
        refund: refund == null ? null : BookingRefund.fromJson(refund),
        reviewable: reviewable,
        review: review == null ? null : PitchReview.fromJson(review),
        ad: ad == null ? null : BookingAd.fromJson(ad),
        adAllowed: adAllowed,
      );
    }
    throw const ServerError();
  }

  final int id;
  final DateTime startsAt;
  final num price;
  final int pitchId;
  final String businessName;
  final String pitchName;
  final String districtName;
  final String provinceName;
  final String address;

  /// Maç başladı. Telefonun saatine bakılmaz, backend söyler.
  final bool started;

  /// Maç bitti.
  final bool ended;

  /// Bu kişi rezervasyonu şu an iptal edebilir (FR-41, FR-42).
  final bool cancellable;

  /// Oyuncunun kendi rezervasyonunda `null`; diğer rollerde doludur.
  final BookingCustomer? customer;

  /// İptal edilmediyse `null`.
  final BookingCancellation? cancellation;

  /// Yalnız oyuncuda ve iptal edildiyse doludur (FR-44).
  final BookingRefund? refund;

  /// Oyuncunun değerlendirme hakkı var (FR-45).
  final bool reviewable;

  /// Oyuncunun yorumu; yazmadıysa veya kaldırıldıysa `null`, diğer rollerde hep `null`.
  final PitchReview? review;

  /// Oyuncunun bu rezervasyon için açık veya dolmuş ilanı; yoksa `null`.
  final BookingAd? ad;

  /// Oyuncu bu rezervasyona şu an ilan açabilir (FR-48).
  final bool adAllowed;
}

/// Rezervasyonun kapanmamış ilanı.
class BookingAd {
  const BookingAd({required this.id, required this.status, required this.openCount});

  factory BookingAd.fromJson(Object json) => switch (json) {
    {'id': final int id, 'status': final String status, 'openCount': final int openCount} =>
      BookingAd(id: id, status: AdStatus.fromCode(status), openCount: openCount),
    _ => throw const ServerError(),
  };

  final int id;
  final AdStatus status;

  /// Bütün satırlarda kalan yerlerin toplamı.
  final int openCount;
}

/// Rezervasyonun müşterisi (FR-30).
class BookingCustomer {
  const BookingCustomer({required this.fullName, required this.phone, required this.enteredBy});

  factory BookingCustomer.fromJson(Object json, {required bool byPhone}) => switch (json) {
    {
      'fullName': final String fullName,
      'phone': final String phone,
      'enteredByName': final String? enteredBy,
    }
        when byPhone == (enteredBy != null) =>
      BookingCustomer(fullName: fullName, phone: phone, enteredBy: enteredBy),
    _ => throw const ServerError(),
  };

  final String fullName;
  final String phone;

  /// Telefon rezervasyonunu girenin adı; uygulamadan yapıldıysa `null`.
  final String? enteredBy;
}

/// Rezervasyonun iptali.
class BookingCancellation {
  const BookingCancellation({
    required this.at,
    required this.role,
    required this.name,
    required this.reason,
  });

  factory BookingCancellation.fromJson(Object? json, {required bool named}) => switch (json) {
    {
      'cancelledAt': final String cancelledAt,
      'role': final String role,
      'name': final String? name,
      'reason': final String? reason,
    }
        when named == (name != null) =>
      BookingCancellation(
        at: readTime(cancelledAt),
        role: UserRole.fromCode(role),
        name: name,
        reason: reason,
      ),
    _ => throw const ServerError(),
  };

  final DateTime at;
  final UserRole role;

  /// İptal edenin adı; oyuncuya gösterilmez, onda `null`'dır.
  final String? name;

  /// Oyuncunun kendi iptalinde `null`.
  final String? reason;
}

/// Oyuncuya yapılan iade (FR-43).
class BookingRefund {
  const BookingRefund({required this.amount, required this.at});

  factory BookingRefund.fromJson(Object json) => switch (json) {
    {'amount': final num amount, 'refundedAt': final String refundedAt} => BookingRefund(
      amount: amount,
      at: readTime(refundedAt),
    ),
    _ => throw const ServerError(),
  };

  final num amount;
  final DateTime at;
}
