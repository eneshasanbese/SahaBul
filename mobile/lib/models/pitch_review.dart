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
    required this.complainable,
    required this.complained,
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
      'complainable': final bool complainable,
      'complained': final bool complained,
    } =>
      PitchReview(
        id: id,
        authorName: authorName,
        createdAt: readTime(createdAt),
        rating: rating,
        comment: comment,
        replies: [for (final reply in replies) PitchReviewReply.fromJson(reply)],
        complainable: complainable,
        complained: complained,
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

  /// Kişi bu yorumu şu an şikâyet edebilir (FR-62).
  final bool complainable;

  /// Kişi bu yorumu şikâyet etti.
  final bool complained;

  /// Kişinin yorumu, [replyId] verilirse o cevabı şikâyet ettiği hâli.
  PitchReview withComplaint([int? replyId]) => PitchReview(
    id: id,
    authorName: authorName,
    createdAt: createdAt,
    rating: rating,
    comment: comment,
    replies: [for (final reply in replies) reply.id == replyId ? reply.withComplaint() : reply],
    complainable: replyId != null && complainable,
    complained: replyId == null || complained,
  );
}

class PitchReviewReply {
  const PitchReviewReply({
    required this.id,
    required this.authorName,
    required this.byBusiness,
    required this.createdAt,
    required this.text,
    required this.complainable,
    required this.complained,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchReviewReply.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'authorName': final String authorName,
      'businessReply': final bool byBusiness,
      'createdAt': final String createdAt,
      'text': final String text,
      'complainable': final bool complainable,
      'complained': final bool complained,
    } =>
      PitchReviewReply(
        id: id,
        authorName: authorName,
        byBusiness: byBusiness,
        createdAt: readTime(createdAt),
        text: text,
        complainable: complainable,
        complained: complained,
      ),
    _ => throw const ServerError(),
  };

  final int id;

  /// İşletmenin cevabında işletmenin adı.
  final String authorName;
  final bool byBusiness;
  final DateTime createdAt;
  final String text;

  /// Kişi bu cevabı şu an şikâyet edebilir (FR-62).
  final bool complainable;

  /// Kişi bu cevabı şikâyet etti.
  final bool complained;

  /// Kişinin şikâyet ettiği hâli.
  PitchReviewReply withComplaint() => PitchReviewReply(
    id: id,
    authorName: authorName,
    byBusiness: byBusiness,
    createdAt: createdAt,
    text: text,
    complainable: false,
    complained: true,
  );
}
