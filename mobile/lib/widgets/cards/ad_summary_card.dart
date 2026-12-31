import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../models/ad.dart';
import 'player_ad_card.dart';

/// Backend'den gelen ilanın kartı; maçın saati Türkiye saatine çevrilir.
class AdSummaryCard extends StatelessWidget {
  const AdSummaryCard(this.ad, {super.key, this.tag, this.trailing, this.onTap});

  final AdSummary ad;
  final Widget? tag;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PlayerAdCard(
    Formats.turkey(ad.startsAt),
    ad.businessName,
    '${ad.pitchName} · ${ad.districtName}',
    [
      for (final row in ad.positions)
        AdCardRow(row.position.label, row.level.label, row.openCount, row.feePerPerson),
    ],
    tag: tag,
    trailing: trailing,
    onTap: onTap,
  );
}
