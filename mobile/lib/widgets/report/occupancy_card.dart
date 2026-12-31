import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../cards/app_card.dart';
import '../text/note_text.dart';

/// Doluluk yüzdesi, çubuğu ve notu.
class OccupancyCard extends StatelessWidget {
  const OccupancyCard(this.percent, this.note, {super.key});

  final int percent;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(AppCard.side),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 8,
            children: [
              Text(
                Formats.percent(percent),
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
              ),
              Text('doluluk', style: TextStyle(color: colors.textMuted)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: colors.surfaceSecondary,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percent / 100,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          NoteText(note),
        ],
      ),
    );
  }
}
