import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import 'ad_card_frame.dart';
import 'booking_card_body.dart';
import 'position_text.dart';

/// İlanda aranan oyuncu satırı; [openSpots] 0 ise satır doludur.
class AdCardRow {
  const AdCardRow(this.position, this.level, this.openSpots, this.fee);

  final String position;
  final String level;
  final int openSpots;
  final num fee;
}

/// Oyuncu ilanı kartı. [startsAt] Türkiye saatidir; [pitchLine] "saha adı · ilçe".
class PlayerAdCard extends StatelessWidget {
  const PlayerAdCard(
    this.startsAt,
    this.businessName,
    this.pitchLine,
    this.positions, {
    super.key,
    this.tag,
    this.trailing,
    this.onTap,
  });

  final DateTime startsAt;
  final String businessName;
  final String pitchLine;
  final List<AdCardRow> positions;
  final Widget? tag;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AdCardFrame(
    BookingCardBody(startsAt, businessName, pitchLine, tag: tag, trailing: trailing),
    [for (final position in positions) _PositionLine(position)],
    onTap: onTap,
  );
}

class _PositionLine extends StatelessWidget {
  const _PositionLine(this.position);

  final AdCardRow position;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final full = position.openSpots == 0;
    return Row(
      spacing: 8,
      children: [
        Expanded(child: PositionText(position.position, position.level, faded: full)),
        Text(
          full ? 'Doldu' : '${position.openSpots} yer · ${Formats.fee(position.fee)}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: full ? colors.hint : colors.text,
          ),
        ),
      ],
    );
  }
}
