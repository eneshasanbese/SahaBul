import 'package:flutter/widgets.dart';

import '../layout/line.dart';
import '../text/bold_spans.dart';
import 'app_card.dart';
import 'app_row.dart';
import 'status_tag.dart';

/// Kaydın durumu, açıklaması ve gerekiyorsa altında yapılabilecek işlem.
class StatusCard extends StatelessWidget {
  const StatusCard(this.tag, this.text, {super.key, this.row});

  final StatusTag tag;

  /// Kalın kısmı `**` arasında yazılır.
  final String text;
  final AppRow? row;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              tag,
              Text.rich(TextSpan(children: boldSpans(text))),
            ],
          ),
        ),
        if (row != null) ...[const Line(indent: AppCard.side), row!],
      ],
    ),
  );
}
