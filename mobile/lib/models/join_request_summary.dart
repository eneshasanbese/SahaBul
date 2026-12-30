import '../core/errors/app_error.dart';
import 'ad.dart';
import 'json_time.dart';

/// Oyuncunun listesindeki katılma isteği; backend'in `JoinRequestCardResponse` cevabı.
class JoinRequestSummary {
  const JoinRequestSummary({
    required this.id,
    required this.adId,
    required this.status,
    required this.matchCancelled,
    required this.businessName,
    required this.pitchName,
    required this.districtName,
    required this.startsAt,
    required this.position,
    required this.level,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory JoinRequestSummary.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'adId': final int adId,
      'status': final String status,
      'matchCancelled': final bool matchCancelled,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'districtName': final String districtName,
      'startsAt': final String startsAt,
      'position': final String position,
      'level': final String level,
    } =>
      JoinRequestSummary(
        id: id,
        adId: adId,
        status: JoinRequestStatus.fromCode(status),
        matchCancelled: matchCancelled,
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        startsAt: readTime(startsAt),
        position: PlayerPosition.fromCode(position),
        level: PlayerLevel.fromCode(level),
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final int adId;
  final JoinRequestStatus status;

  /// Rezervasyon iptal edildi; istek kabul edilmiş kalır.
  final bool matchCancelled;
  final String businessName;
  final String pitchName;
  final String districtName;
  final DateTime startsAt;
  final PlayerPosition position;
  final PlayerLevel level;
}
