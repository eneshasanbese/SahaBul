import '../models/pitch_review.dart';
import '../models/pitch_reviews.dart';
import '../services/api_client.dart';

/// Sahanın yorumları ve cevapları.
class ReviewRepository {
  const ReviewRepository(this._api);

  static const _pageSize = 20;

  final ApiClient _api;

  Future<PitchReviews> ofPitch(int pitchId, int page) async => PitchReviews.fromJson(
    await _api.get('/api/pitches/$pitchId/reviews', query: {'page': page, 'size': _pageSize}),
  );

  /// Yorumu bütün cevaplarıyla döndürür (FR-47).
  Future<PitchReview> reply(int reviewId, String text) async =>
      PitchReview.fromJson(await _api.post('/api/reviews/$reviewId/replies', body: {'text': text}));
}
