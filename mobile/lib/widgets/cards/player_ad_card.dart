import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../layout/line.dart';
import 'app_card.dart';
import 'booking_summary.dart';

/// İlanda aranan oyuncu satırı; [openSpots] 0 ise satır doludur.
class AdPosition {
  const AdPosition(this.position, this.level, this.openSpots, this.fee);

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
  final List<AdPosition> positions;
  final Widget? tag;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: BookingSummary(startsAt, businessName, pitchLine, tag: tag, trailing: trailing),
        ),
        const Line(),
        Padding(
          padding: const EdgeInsets.only(top: 9, bottom: 11),
          child: Column(
            spacing: 5,
            children: [for (final position in positions) _PositionLine(position)],
          ),
        ),
      ],
    ),
  );
}

class _PositionLine extends StatelessWidget {
  const _PositionLine(this.position);

  final AdPosition position;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final full = position.openSpots == 0;
    final color = full ? colors.hint : colors.text;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: position.position,
              children: [
                TextSpan(
                  text: ' · ${position.level}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: full ? colors.hint : colors.textMuted,
                  ),
                ),
              ],
            ),
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color),
          ),
        ),
        Text(
          full ? 'Doldu' : '${position.openSpots} yer · ${Formats.fee(position.fee)}',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}
