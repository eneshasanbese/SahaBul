import 'package:flutter/widgets.dart';

import '../../models/calendar.dart';
import '../../widgets/calendar/slot_gap_note.dart';
import '../../widgets/calendar/slot_row.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/layout/content_width.dart';

/// Günün kayan saatleri; bugün, içinde bulunulan saat üstte duracak kadar kaymış açılır.
class SlotList extends StatefulWidget {
  const SlotList(this.day, this.onTap, {super.key, required this.canEdit});

  final CalendarDay day;

  /// Satıra dokununca yapılacak iş; dokunulmayan satırda `null` döndürür.
  final VoidCallback? Function(CalendarSlot slot) onTap;

  /// Kişi sahayı değiştirebilir mi; değilse ne yapacağını anlatan cümle yazmaz.
  final bool canEdit;

  @override
  State<SlotList> createState() => _SlotListState();
}

class _SlotListState extends State<SlotList> {
  final _currentRow = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_currentRow.currentContext case final row?) Scrollable.ensureVisible(row);
    });
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    return SingleChildScrollView(
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: day.slots.isEmpty
              ? InfoBox(_closedText(day))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    for (final (index, slot) in day.slots.indexed) ...[
                      if (day.gapBefore(index) case final gap?) SlotGapNote(gap),
                      SlotRow(
                        slot,
                        key: index == day.current ? _currentRow : null,
                        onTap: widget.onTap(slot),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  String _closedText(CalendarDay day) => [
    day.hoursEntered ? 'Saha bu gün kapalı.' : 'Bu sahanın çalışma saatleri girilmemiş.',
    if (widget.canEdit)
      day.hoursEntered
          ? "Çalışma saatlerini Sahalar'dan değiştirebilirsin."
          : "Sahalar'dan ekleyebilirsin.",
  ].join(' ');
}
