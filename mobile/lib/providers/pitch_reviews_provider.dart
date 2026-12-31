import '../core/errors/app_error.dart';
import '../core/paged_provider.dart';
import '../core/view_state.dart';
import '../models/complaint.dart';
import '../models/page_result.dart';
import '../models/pitch_review.dart';
import '../models/pitch_reviews.dart';
import '../repositories/complaint_repository.dart';
import '../repositories/review_repository.dart';

/// Sahanın bütün yorumları, cevap yazma ve şikâyet (FR-46, FR-47, FR-62).
class PitchReviewsProvider extends PagedProvider<PitchReview> {
  PitchReviewsProvider(this._reviews, this._complaints, this._pitchId);

  final ReviewRepository _reviews;
  final ComplaintRepository _complaints;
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

  /// Yorumu, [replyId] verilirse o cevabı şikâyet eder ve yalnız onun bayrağını doldurur.
  Future<void> complain(
    int reviewId,
    int? replyId,
    ComplaintReason reason,
    String? description,
  ) async {
    await (replyId == null
        ? _complaints.send(ComplaintType.review, reviewId, reason, description)
        : _complaints.send(ComplaintType.reply, replyId, reason, description));
    // Pencere açıkken yenilenen listede yeni cevap olabilir; o anki kart kopyalanır.
    if (state case DataState(:final data)) {
      data.items
          .where((review) => review.id == reviewId)
          .map((review) => review.withComplaint(replyId))
          .forEach(replace);
    }
  }
}
