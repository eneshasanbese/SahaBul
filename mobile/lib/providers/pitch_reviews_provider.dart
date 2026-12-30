import '../core/errors/app_error.dart';
import '../core/paged_provider.dart';
import '../models/page_result.dart';
import '../models/pitch_review.dart';
import '../models/pitch_reviews.dart';
import '../repositories/review_repository.dart';

/// Sahanın bütün yorumları ve cevap yazma (FR-46, FR-47).
class PitchReviewsProvider extends PagedProvider<PitchReview> {
  PitchReviewsProvider(this._reviews, this._pitchId);

  final ReviewRepository _reviews;
  final int _pitchId;

  PitchReviews? _summary;

  /// Puan özetini taşıyan son cevap; ilk cevaba kadar `null`.
  PitchReviews? get summary => _summary;

  @override
  Future<PageResult<PitchReview>> fetchPage(int page) async =>
      (_summary = await _reviews.ofPitch(_pitchId, page)).page;

  @override
  Object idOf(PitchReview item) => item.id;

  @override
  bool replacesData(AppError error) => error.notFound || error.ownerSuspended;

  /// Kart yeni cevaplarla yerinde değişir; liste yeniden istenmez.
  Future<void> reply(int reviewId, String text) async =>
      replace(await _reviews.reply(reviewId, text));
}
