import '../core/errors/app_error.dart';
import 'ad.dart';
import 'json_time.dart';
import 'pitch_review.dart';

/// Şikâyet edilen içeriğin türü.
enum ComplaintType {
  review('REVIEW', 'Yorum'),
  reply('REPLY', 'Cevap'),
  ad('AD', 'İlan');

  const ComplaintType(this.code, this.label);

  /// Backend'deki adı.
  final String code;
  final String label;

  /// Tanınmayan adda [ServerError] fırlatır.
  static ComplaintType fromCode(String code) => _byCode(values, (type) => type.code, code);
}

enum ComplaintReason {
  insult('INSULT', 'Hakaret'),
  spam('SPAM', 'Spam'),
  misleading('MISLEADING', 'Yanıltıcı bilgi'),
  other('OTHER', 'Diğer');

  const ComplaintReason(this.code, this.label);

  /// Backend'deki adı.
  final String code;
  final String label;

  /// Tanınmayan adda [ServerError] fırlatır.
  static ComplaintReason fromCode(String code) => _byCode(values, (reason) => reason.code, code);
}

/// Yöneticinin listesini ayıran durum.
enum ComplaintStatus {
  pending('PENDING'),
  resolved('RESOLVED');

  const ComplaintStatus(this.code);

  /// Backend'deki adı.
  final String code;
}

/// Şikâyetin nasıl sonuçlandığı (FR-63).
enum ComplaintResult {
  contentRemoved('CONTENT_REMOVED'),
  rejected('REJECTED');

  const ComplaintResult(this.code);

  /// Backend'deki adı.
  final String code;

  /// Tanınmayan adda [ServerError] fırlatır.
  static ComplaintResult fromCode(String code) => _byCode(values, (result) => result.code, code);
}

T _byCode<T>(List<T> values, String Function(T value) codeOf, String code) =>
    values.firstWhere((value) => codeOf(value) == code, orElse: () => throw const ServerError());

/// Şikâyetin sonucu ve zamanı.
typedef ComplaintOutcome = ({ComplaintResult result, DateTime at});

/// Bekleyen şikâyette `null`; yalnız biri doluysa [ServerError] fırlatır.
ComplaintOutcome? _readOutcome(String? result, String? resolvedAt) =>
    switch ((result, resolvedAt)) {
      (null, null) => null,
      (final result?, final at?) => (result: ComplaintResult.fromCode(result), at: readTime(at)),
      _ => throw const ServerError(),
    };

/// Listedeki şikâyet; backend'in `ComplaintCardResponse` cevabı.
class ComplaintSummary {
  const ComplaintSummary({
    required this.id,
    required this.type,
    required this.reason,
    required this.reporterName,
    required this.createdAt,
    required this.outcome,
    required this.authorName,
    required this.text,
    required this.businessName,
    required this.startsAt,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory ComplaintSummary.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'type': final String type,
      'reason': final String reason,
      'reporterName': final String reporterName,
      'createdAt': final String createdAt,
      'result': final String? result,
      'resolvedAt': final String? resolvedAt,
      'authorName': final String authorName,
      'text': final String? text,
      'businessName': final String businessName,
      'startsAt': final String? startsAt,
    }
        when text != null || startsAt != null =>
      ComplaintSummary(
        id: id,
        type: ComplaintType.fromCode(type),
        reason: ComplaintReason.fromCode(reason),
        reporterName: reporterName,
        createdAt: readTime(createdAt),
        outcome: _readOutcome(result, resolvedAt),
        authorName: authorName,
        text: text,
        businessName: businessName,
        startsAt: startsAt == null ? null : readTime(startsAt),
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final ComplaintType type;
  final ComplaintReason reason;
  final String reporterName;
  final DateTime createdAt;

  /// Bekleyen şikâyette `null`.
  final ComplaintOutcome? outcome;

  /// İçeriği yazan; işletmenin cevabında işletmenin adı.
  final String authorName;

  /// Yorum, cevap veya ilanın notu; notsuz ilanda `null`.
  final String? text;
  final String businessName;

  /// Maçın başlangıcı; yalnız ilanda, [text] yoksa kesin doludur.
  final DateTime? startsAt;
}

/// Tek şikâyet; backend'in `ComplaintDetailResponse` cevabı.
class ComplaintDetail {
  const ComplaintDetail({
    required this.id,
    required this.type,
    required this.reason,
    required this.description,
    required this.reporterName,
    required this.createdAt,
    required this.outcome,
    required this.businessName,
    required this.pitchName,
    required this.content,
    required this.otherPendingCount,
    required this.replyPendingCount,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory ComplaintDetail.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'type': final String typeCode,
      'reason': final String reason,
      'description': final String? description,
      'reporterName': final String reporterName,
      'createdAt': final String createdAt,
      'result': final String? result,
      'resolvedAt': final String? resolvedAt,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'review': final Object? review,
      'reply': final Object? reply,
      'ad': final Object? ad,
      'otherPendingCount': final int otherPendingCount,
      'replyPendingCount': final int replyPendingCount,
    }) {
      final type = ComplaintType.fromCode(typeCode);
      return ComplaintDetail(
        id: id,
        type: type,
        reason: ComplaintReason.fromCode(reason),
        description: description,
        reporterName: reporterName,
        createdAt: readTime(createdAt),
        outcome: _readOutcome(result, resolvedAt),
        businessName: businessName,
        pitchName: pitchName,
        content: switch (type) {
          ComplaintType.review => ReviewContent(PitchReview.fromJson(review)),
          ComplaintType.reply => ReplyContent(
            PitchReviewReply.fromJson(reply),
            PitchReview.fromJson(review),
          ),
          ComplaintType.ad => AdContent.fromJson(ad),
        },
        otherPendingCount: otherPendingCount,
        replyPendingCount: replyPendingCount,
      );
    }
    throw const ServerError();
  }

  final int id;
  final ComplaintType type;
  final ComplaintReason reason;

  /// Şikâyet edenin yazdığı; yazmadıysa `null`.
  final String? description;
  final String reporterName;
  final DateTime createdAt;

  /// Bekleyen şikâyette `null`.
  final ComplaintOutcome? outcome;
  final String businessName;
  final String pitchName;

  /// Kaldırılmış olsa da gelir.
  final ComplaintContent content;

  /// Aynı içeriğin bekleyen diğer şikâyetleri.
  final int otherPendingCount;

  /// Şikâyet edilen yorumun cevaplarına gelmiş bekleyen şikâyetler.
  final int replyPendingCount;

  /// İçerik kaldırılırsa kapanacak şikâyetler, bu şikâyet dahil.
  int get closingCount => 1 + otherPendingCount + replyPendingCount;
}

/// Şikâyet edilen içerik.
sealed class ComplaintContent {
  const ComplaintContent();
}

class ReviewContent extends ComplaintContent {
  const ReviewContent(this.review);

  final PitchReview review;
}

class ReplyContent extends ComplaintContent {
  const ReplyContent(this.reply, this.review);

  final PitchReviewReply reply;

  /// Cevabın yazıldığı yorum.
  final PitchReview review;
}

class AdContent extends ComplaintContent {
  const AdContent({required this.ownerName, required this.note, required this.ad});

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory AdContent.fromJson(dynamic json) => switch (json) {
    {'ownerName': final String ownerName, 'note': final String? note, 'card': final Object card} =>
      AdContent(ownerName: ownerName, note: note, ad: AdSummary.fromJson(card)),
    _ => throw const ServerError(),
  };

  final String ownerName;
  final String? note;
  final AdSummary ad;
}
