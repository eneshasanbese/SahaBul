import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../models/pitch_review.dart';
import '../buttons/complaint_flag.dart';
import '../cards/reply_tile.dart';
import '../cards/review_card.dart';

/// Backend'den gelen yorumun kartı; tarihler Türkiye saatine çevrilir.
class PitchReviewCard extends StatelessWidget {
  const PitchReviewCard(
    this.review, {
    super.key,
    required this.today,
    this.onReply,
    this.onComplain,
  });

  final PitchReview review;
  final DateTime today;
  final VoidCallback? onReply;

  /// Verilirse şikâyet bayrakları çizilir; yorumun kendisi şikâyet ediliyorsa cevap
  /// `null`'dur.
  final void Function(PitchReviewReply? reply)? onComplain;

  @override
  Widget build(BuildContext context) => ReviewCard(
    review.authorName,
    Formats.turkey(review.createdAt),
    review.rating,
    review.comment,
    [
      for (final reply in review.replies)
        ReplyData(
          reply.authorName,
          Formats.turkey(reply.createdAt),
          reply.text,
          isBusiness: reply.byBusiness,
          flag: _flag(
            'Cevabı şikâyet et',
            reply,
            complainable: reply.complainable,
            complained: reply.complained,
          ),
        ),
    ],
    today: today,
    flag: _flag(
      'Yorumu şikâyet et',
      null,
      complainable: review.complainable,
      complained: review.complained,
    ),
    onReply: onReply,
  );

  Widget? _flag(
    String label,
    PitchReviewReply? reply, {
    required bool complainable,
    required bool complained,
  }) {
    final onComplain = this.onComplain;
    if (onComplain == null || !(complainable || complained)) return null;
    return ComplaintFlag(complained: complained, label: label, onTap: () => onComplain(reply));
  }
}
