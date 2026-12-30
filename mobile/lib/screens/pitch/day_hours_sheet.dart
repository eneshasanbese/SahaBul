import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/week_text.dart';
import '../../models/working_hours.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/check_row.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/fields/switch_row.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/hour_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';

/// Gün penceresinde seçilenler; [everyDay] ise [hours] yedi güne de uygulanır.
typedef DayHoursChoice = ({DayHours hours, bool everyDay});

/// Bir günün saatlerini seçtirir; istek göndermez. Seçilmezse `null` döndürür.
Future<DayHoursChoice?> showDayHoursSheet(BuildContext context, int dayOfWeek, DayHours? hours) =>
    showAppSheet(context, (_) => _DayHoursSheet(dayOfWeek, hours));

class _DayHoursSheet extends StatefulWidget {
  const _DayHoursSheet(this.dayOfWeek, this.hours);

  final int dayOfWeek;

  /// Günün saati; girilmediyse `null`.
  final DayHours? hours;

  @override
  State<_DayHoursSheet> createState() => _DayHoursSheetState();
}

class _DayHoursSheetState extends State<_DayHoursSheet> {
  late bool _isOpen = !(widget.hours?.isClosed ?? false);
  late int? _open = widget.hours?.open;
  late int? _close = widget.hours?.close;
  bool _everyDay = false;
  bool _showsError = false;

  /// Açılış veya kapanış eksikse `null`.
  DayHours? get _hours {
    if (!_isOpen) return const DayHours.closed();
    return switch ((_open, _close)) {
      (final open?, final close?) => DayHours(open, close),
      _ => null,
    };
  }

  /// Seçilmiş saatler gün kapatılınca da durur.
  void _switchOpen(bool isOpen) => setState(() {
    _isOpen = isOpen;
    _showsError = false;
  });

  Future<void> _selectOpen() async {
    final hour = await showHourSheet(context, 'Açılış seç', selected: _open);
    if (hour != null && mounted) setState(() => _open = hour);
  }

  Future<void> _selectClose() async {
    final hour = await showHourSheet(context, 'Kapanış seç', selected: _close);
    if (hour != null && mounted) setState(() => _close = hour);
  }

  void _finish() {
    if (_hours case final hours?) {
      Navigator.pop(context, (hours: hours, everyDay: _everyDay));
    } else {
      setState(() => _showsError = true);
    }
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    WeekText.day(widget.dayOfWeek),
    [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchRow('Bu gün açık', _isOpen, _switchOpen),
          const SizedBox(height: 8),
          _hourFields(),
          const SizedBox(height: 6),
          CheckRow(
            'Bütün günlere uygula',
            _everyDay,
            (everyDay) => setState(() => _everyDay = everyDay),
          ),
        ],
      ),
    ],
    aboveFooter: 8,
    footer: PrimaryButton('Tamam', _finish),
  );

  /// Hata yazısı iki saat de seçilince kalkar; yalnız eksik alanın kenarı renklidir.
  Widget _hourFields() {
    final hours = _hours;
    final hasError = _showsError && hours == null;
    return FieldPair(
      SelectField(
        'Açılış',
        _open == null ? null : Formats.hour(_open!),
        _isOpen ? _selectOpen : null,
        error: hasError && _open == null ? '' : null,
      ),
      SelectField(
        'Kapanış',
        _close == null ? null : Formats.hour(_close!),
        _isOpen ? _selectClose : null,
        error: hasError && _close == null ? '' : null,
      ),
      helper: hours == null ? null : WeekText.closing(widget.dayOfWeek, hours),
      error: hasError ? 'Açılış ve kapanış saatini seç.' : null,
    );
  }
}
