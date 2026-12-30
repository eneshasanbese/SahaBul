import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../models/pitch_review.dart';
import '../cards/reply_tile.dart';
import '../cards/review_card.dart';

/// Backend'den gelen yorumun kartı; tarihler Türkiye saatine çevrilir.
class PitchReviewCard extends StatelessWidget {
  const PitchReviewCard(this.review, {super.key, required this.today, this.onReply});

  final PitchReview review;
  final DateTime today;
  final VoidCallback? onReply;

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
        ),
    ],
    today: today,
    onReply: onReply,
  );
}
