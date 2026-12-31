import 'package:flutter/widgets.dart';

import '../../core/day_range.dart';
import '../../core/formats.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/month_calendar.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// "Aralık seç" penceresi; [initial] seçili açılır. Uygulanmadan kapatılırsa `null`
/// döndürür.
Future<DayRange?> showRangeSheet(BuildContext context, DayRange initial) =>
    showAppSheet(context, (_) => _RangeSheet(initial));

class _RangeSheet extends StatefulWidget {
  const _RangeSheet(this.initial);

  final DayRange initial;

  @override
  State<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<_RangeSheet> {
  final _today = Formats.today();
  late DayRange _range = widget.initial;

  /// "1 Aralık – 24 Aralık"; tek günse "24 Aralık".
  String get _note {
    final DayRange(:first, :end) = _range;
    return [
      Formats.date(first, today: _today),
      if (end != first) Formats.date(end, today: _today),
    ].join(' – ');
  }

  /// Bitiş seçilmediyse tek gündür. Aralık kapalı döner; böylece pencere yeniden
  /// açılınca ilk dokunuş yeni başlangıç olur.
  void _apply() => Navigator.pop(context, DayRange(_range.first, _range.end));

  @override
  Widget build(BuildContext context) => SheetFrame('Aralık seç', [
    NoteText(_note),
    MonthCalendar(
      _today,
      _range,
      (day) => !day.isAfter(_today),
      (range) => setState(() => _range = range),
      range: true,
    ),
  ], footer: PrimaryButton('Uygula', _apply));
}
