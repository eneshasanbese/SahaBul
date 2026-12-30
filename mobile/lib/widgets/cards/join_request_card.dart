import 'package:flutter/widgets.dart';

import 'ad_card_frame.dart';
import 'booking_card_body.dart';
import 'position_text.dart';

/// Katılma isteği kartı. [startsAt] Türkiye saatidir; [pitchLine] "saha adı · ilçe".
class JoinRequestCard extends StatelessWidget {
  const JoinRequestCard(
    this.startsAt,
    this.businessName,
    this.pitchLine,
    this.position,
    this.level,
    this.tag, {
    super.key,
    this.onTap,
  });

  final DateTime startsAt;
  final String businessName;
  final String pitchLine;
  final String position;
  final String level;
  final Widget tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      AdCardFrame(BookingCardBody(startsAt, businessName, pitchLine), [
        // Etiket yanına sığmazsa alt satıra geçer.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            PositionText(position, level, before: 'İsteğin:'),
            tag,
          ],
        ),
      ], onTap: onTap);
}
