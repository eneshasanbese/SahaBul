import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import 'card_subtitle.dart';
import 'card_title.dart';
import 'date_box.dart';

/// Rezervasyon ve ilan kartının ortak içeriği: tarih kutusu, yer ve saat.
class BookingCardBody extends StatelessWidget {
  const BookingCardBody(
    this.startsAt,
    this.businessName,
    this.pitchLine, {
    super.key,
    this.price,
    this.tag,
    this.trailing,
  });

  final DateTime startsAt;
  final String businessName;
  final String pitchLine;
  final num? price;
  final Widget? tag;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      DateBox(startsAt),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(child: CardTitle(businessName)),
                if (price != null)
                  Text(Formats.money(price!), style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            CardSubtitle(pitchLine),
            const SizedBox(height: 3),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        Formats.hourRange(startsAt.hour),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: context.colors.textSecondary,
                        ),
                      ),
                      ?tag,
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
