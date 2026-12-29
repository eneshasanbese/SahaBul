import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'app_card.dart';

/// [InfoCard]'daki etiket ve değer; [isNote] serbest yazılı değerdir.
class InfoItem {
  const InfoItem(this.label, this.value, {this.isNote = false});

  final String label;
  final String value;
  final bool isNote;
}

/// Alt alta etiket ve değer çiftleri.
class InfoCard extends StatelessWidget {
  const InfoCard(this.items, {super.key});

  final List<InfoItem> items;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 10),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 7,
      children: [
        for (final item in items)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.label, style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
              Text(
                item.value,
                style: TextStyle(fontWeight: item.isNote ? FontWeight.w400 : FontWeight.w600),
              ),
            ],
          ),
      ],
    ),
  );
}
