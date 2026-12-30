import 'package:flutter/widgets.dart';

import '../../models/pitch_status.dart';
import '../business/pitch_status_tag.dart';
import '../cards/card_subtitle.dart';
import '../cards/card_title.dart';
import '../cards/pitch_card.dart';
import '../cards/rating_line.dart';

/// Sahanın, işletmesine görünen kartı.
class BusinessPitchCard extends StatelessWidget {
  const BusinessPitchCard(
    this.photoUrl,
    this.name,
    this.kind, {
    super.key,
    required this.averageRating,
    required this.reviewCount,
    required this.status,
    required this.onTap,
  });

  final String? photoUrl;
  final String name;

  /// "Kapalı saha · 7'ye 7".
  final String kind;
  final num? averageRating;
  final int reviewCount;
  final PitchStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PitchCard(
    photoUrl,
    [CardTitle(name), CardSubtitle(kind), RatingLine(averageRating, reviewCount)],
    bottom: PitchStatusTag(status),
    onTap: onTap,
  );
}
