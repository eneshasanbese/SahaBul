import '../core/errors/app_error.dart';
import 'pitch_status.dart';

/// Sahalar'daki saha; backend'in `PitchSummaryResponse` cevabı.
class PitchSummary {
  const PitchSummary({
    required this.id,
    required this.name,
    required this.covered,
    required this.playersPerSide,
    required this.status,
    required this.coverPhotoId,
    required this.averageRating,
    required this.reviewCount,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchSummary.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'covered': final bool covered,
      'playersPerSide': final int playersPerSide,
      'status': final String code,
      'coverPhotoId': final int? coverPhotoId,
      'averageRating': final num? averageRating,
      'reviewCount': final int reviewCount,
    }) {
      if (PitchStatus.byCode[code] case final status?) {
        return PitchSummary(
          id: id,
          name: name,
          covered: covered,
          playersPerSide: playersPerSide,
          status: status,
          coverPhotoId: coverPhotoId,
          averageRating: averageRating,
          reviewCount: reviewCount,
        );
      }
    }
    throw const ServerError();
  }

  final int id;
  final String name;
  final bool covered;
  final int playersPerSide;
  final PitchStatus status;

  /// Fotoğrafı olmayan sahada `null`.
  final int? coverPhotoId;

  /// Yorumu olmayan sahada `null`.
  final num? averageRating;
  final int reviewCount;
}
