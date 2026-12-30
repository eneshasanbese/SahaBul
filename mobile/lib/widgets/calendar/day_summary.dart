import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../text/note_text.dart';

/// Günün tarihi ve sağında saatlerin sayıları.
class DaySummary extends StatelessWidget {
  const DaySummary(this.date, this.counts, {super.key});

  final DateTime date;

  /// Saha o gün kapalıysa `null`.
  final String? counts;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Text(Formats.dayDate(date), style: const TextStyle(fontWeight: FontWeight.w700)),
      Expanded(
        child: Align(
          alignment: Alignment.topRight,
          child: counts == null ? null : NoteText(counts!, textAlign: TextAlign.end),
        ),
      ),
    ],
  );
}
