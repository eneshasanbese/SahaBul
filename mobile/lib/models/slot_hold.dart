import '../core/countdown.dart';
import '../core/errors/app_error.dart';
import 'json_time.dart';

/// Ödeme için ayrılan saat; backend'in `HoldResponse` cevabı (FR-28).
///
/// Sonradan okunamaz, bu yüzden Ödeme ekranına taşınır.
class SlotHold {
  const SlotHold({
    required this.id,
    required this.businessName,
    required this.pitchName,
    required this.districtName,
    required this.startsAt,
    required this.price,
    required this.expiresAt,
    required this.nonRefundable,
  });

  /// Cevap gelince çağrılır: [expiresAt] o anki saatle hesaplanır. Beklenmeyen
  /// veride [ServerError] fırlatır.
  factory SlotHold.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'districtName': final String districtName,
      'startsAt': final String startsAt,
      'price': final num price,
      'remainingSeconds': final int remainingSeconds,
      'nonRefundable': final bool nonRefundable,
    } =>
      SlotHold(
        id: id,
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        startsAt: readTime(startsAt),
        price: price,
        expiresAt: Countdown.now().add(Duration(seconds: remainingSeconds)),
        nonRefundable: nonRefundable,
      ),
    _ => throw const ServerError(),
  };

  /// Rezervasyonun kimliği.
  final int id;
  final String businessName;
  final String pitchName;
  final String districtName;
  final DateTime startsAt;
  final num price;

  /// Telefonun saatine göre sürenin dolacağı an.
  final DateTime expiresAt;

  /// Maça 3 saatten az kaldı; ödenince iptal ve iade edilemez (FR-29).
  final bool nonRefundable;
}
