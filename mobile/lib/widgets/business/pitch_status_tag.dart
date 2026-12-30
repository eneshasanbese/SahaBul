import 'package:flutter/widgets.dart';

import '../../models/pitch_status.dart';
import '../cards/status_tag.dart';

/// Sahanın durum etiketi.
class PitchStatusTag extends StatelessWidget {
  const PitchStatusTag(this.status, {super.key});

  final PitchStatus status;

  @override
  Widget build(BuildContext context) => StatusTag(status.label, switch (status) {
    PitchStatus.published => StatusTone.positive,
    PitchStatus.unpublished => StatusTone.neutral,
    PitchStatus.hoursMissing || PitchStatus.pricesMissing => StatusTone.negative,
  });
}
