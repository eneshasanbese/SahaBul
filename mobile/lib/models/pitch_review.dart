import '../core/errors/app_error.dart';
import 'json_time.dart';

/// Sahaya yazılmış yorum ve cevapları; backend'in `ReviewResponse` cevabı.
class PitchReview {
  const PitchReview({
    required this.id,
    required this.authorName,
    required this.createdAt,
    required this.rating,
    required this.comment,
    required this.replies,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchReview.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'authorName': final String authorName,
      'createdAt': final String createdAt,
      'rating': final int rating,
      'comment': final String comment,
      'replies': final List<dynamic> replies,
    } =>
      PitchReview(
        id: id,
        authorName: authorName,
        createdAt: readTime(createdAt),
        rating: rating,
        comment: comment,
        replies: [for (final reply in replies) PitchReviewReply.fromJson(reply)],
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final String authorName;
  final DateTime createdAt;

  /// 1–5.
  final int rating;
  final String comment;

  /// Eskiden yeniye.
  final List<PitchReviewReply> replies;
}

class PitchReviewReply {
  const PitchReviewReply({
    required this.id,
    required this.authorName,
    required this.byBusiness,
    required this.createdAt,
    required this.text,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchReviewReply.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'authorName': final String authorName,
      'businessReply': final bool byBusiness,
      'createdAt': final String createdAt,
      'text': final String text,
    } =>
      PitchReviewReply(
        id: id,
        authorName: authorName,
        byBusiness: byBusiness,
        createdAt: readTime(createdAt),
        text: text,
      ),
    _ => throw const ServerError(),
  };

  final int id;

  /// İşletmenin cevabında işletmenin adı.
  final String authorName;
  final bool byBusiness;
  final DateTime createdAt;
  final String text;
}
