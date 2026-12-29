import 'package:flutter/widgets.dart';

import 'app_card.dart';
import 'booking_card_body.dart';

/// Rezervasyon kartı. [startsAt] Türkiye saatidir; [pitchLine] "saha adı · ilçe".
class BookingCard extends StatelessWidget {
  const BookingCard(
    this.startsAt,
    this.businessName,
    this.pitchLine, {
    super.key,
    this.price,
    this.tag,
    this.trailing,
    this.onTap,
  });

  final DateTime startsAt;
  final String businessName;
  final String pitchLine;
  final num? price;
  final Widget? tag;

  /// Saat satırının en sağındaki ek bilgi.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
    onTap: onTap,
    BookingCardBody(startsAt, businessName, pitchLine, price: price, tag: tag, trailing: trailing),
  );
}
