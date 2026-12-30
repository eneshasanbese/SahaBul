import '../core/errors/app_error.dart';
import 'page_result.dart';
import 'pitch_review.dart';

/// Sahanın puan özeti ve yorumlarının bir sayfası; backend'in `PitchReviewsResponse`
/// cevabı.
class PitchReviews {
  const PitchReviews({
    required this.businessName,
    required this.pitchName,
    required this.averageRating,
    required this.reviewCount,
    required this.page,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchReviews.fromJson(dynamic json) => switch (json) {
    {
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'averageRating': final num? averageRating,
      'reviewCount': final int reviewCount,
      'reviews': final Object reviews,
    } =>
      PitchReviews(
        businessName: businessName,
        pitchName: pitchName,
        averageRating: averageRating,
        reviewCount: reviewCount,
        page: PageResult.fromJson(reviews, PitchReview.fromJson),
      ),
    _ => throw const ServerError(),
  };

  final String businessName;
  final String pitchName;

  /// Yorum yoksa `null`.
  final num? averageRating;
  final int reviewCount;

  /// Yeniden eskiye.
  final PageResult<PitchReview> page;
}
