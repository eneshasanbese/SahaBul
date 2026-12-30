import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/pitch_reviews.dart';

import '../support/review_json.dart';

void main() {
  test('özet ve yorumlar okunur', () {
    final reviews = PitchReviews.fromJson(pitchReviewsJson([reviewJson(12)], hasNext: true));
    expect((reviews.businessName, reviews.pitchName), ('Merkez Halı Saha', 'A Sahası'));
    expect((reviews.averageRating, reviews.reviewCount), (4.6, 38));
    expect(reviews.page.items.single.id, 12);
    expect(reviews.page.hasNext, isTrue);
  });

  test('yorum yoksa ortalama da yoktur', () {
    expect(PitchReviews.fromJson(pitchReviewsJson([])).averageRating, isNull);
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    for (final json in [
      null,
      <String, dynamic>{},
      pitchReviewsJson([])..remove('averageRating'),
      pitchReviewsJson([])..['reviews'] = null,
      pitchReviewsJson([reviewJson(1)..remove('rating')]),
    ]) {
      expect(() => PitchReviews.fromJson(json), throwsA(isA<ServerError>()), reason: '$json');
    }
  });
}
