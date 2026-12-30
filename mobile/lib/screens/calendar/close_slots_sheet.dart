import 'package:flutter/widgets.dart';

import '../../core/action_state.dart';
import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/formats.dart';
import '../../core/slot_text.dart';
import '../../models/booking_conflict.dart';
import '../../models/calendar.dart';
import '../../providers/calendar_day_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/booking_conflicts.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// [slot]'tan başlayarak bir veya daha çok saati kapatır (FR-20).
///
/// Saatlerden biri doluysa çakışmaları gösterir (FR-21).
Future<void> showCloseSlotsSheet(
  BuildContext context,
  CalendarDayProvider provider,
  String pitchName,
  CalendarDay day,
  CalendarSlot slot,
) async {
  var notBookable = false;
  var conflicts = const <BookingConflict>[];

  /// Pencerede yazmayan hatalarda da pencere kapanır.
  Future<void> close(DateTime startsAt, int hourCount) async {
    try {
      await provider.close(startsAt, hourCount);
    } on ApiError catch (error) {
      if (error.hasCode('PITCH_HAS_BOOKINGS')) {
        conflicts = BookingConflict.listOf(error);
      } else if (error.hasCode('SLOT_NOT_BOOKABLE')) {
        notBookable = true;
      } else if (!error.ownerSuspended) {
        rethrow;
      }
    }
  }

  await showAppSheet<void>(context, (_) => _CloseSlotsSheet(pitchName, day, slot, close));
  if (!context.mounted) return;
  provider.afterSheet();
  if (notBookable) AppStrip.info(context, SlotText.notBookable);
  if (conflicts.isNotEmpty) {
    await showBookingConflicts(
      context,
      'Saatler kapatılamadı',
      conflicts.length == 1
          ? 'Önce bu rezervasyonu iptal etmelisin:'
          : 'Önce bu rezervasyonları iptal etmelisin:',
      conflicts,
    );
  }
}

class _CloseSlotsSheet extends StatefulWidget {
  const _CloseSlotsSheet(this.pitchName, this.day, this.slot, this.onClose);

  final String pitchName;
  final CalendarDay day;
  final CalendarSlot slot;
  final Future<void> Function(DateTime startsAt, int hourCount) onClose;

  @override
  State<_CloseSlotsSheet> createState() => _CloseSlotsSheetState();
}

class _CloseSlotsSheetState extends State<_CloseSlotsSheet> {
  final _action = ActionState();
  late CalendarSlot _start = widget.slot;
  int _hourCount = 1;

  @override
  void dispose() {
    _action.dispose();
    super.dispose();
  }

  Future<void> _selectStart() async {
    final start = await showSelectSheet(
      context,
      'Başlangıç seç',
      () => [
        for (final slot in widget.day.startOptions) SelectOption(slot, Formats.hour(slot.hour)),
      ],
      selected: _start,
    );
    if (start == null || start == _start || !mounted) return;
    setState(() {
      _start = start;
      _hourCount = 1;
    });
  }

  Future<void> _selectEnd() async {
    final hourCount = await showSelectSheet(
      context,
      'Bitiş seç',
      () => [
        for (var count = 1; count <= widget.day.span(_start); count++)
          SelectOption(count, _endAfter(count)),
      ],
      selected: _hourCount,
    );
    if (hourCount != null && mounted) setState(() => _hourCount = hourCount);
  }

  String _endAfter(int hourCount) => Formats.hour((_start.hour + hourCount) % Duration.hoursPerDay);

  Future<void> _close() async {
    final closed = await _action.run(() => widget.onClose(_start.startsAt, _hourCount));
    if (closed && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _action,
    builder: (_, _) => SheetFrame(
      'Saati kapat',
      [
        FieldPair(
          SelectField('Başlangıç', Formats.hour(_start.hour), _selectStart),
          SelectField('Bitiş', _endAfter(_hourCount), _selectEnd),
          helper: '$_hourCount saat kapanacak.',
        ),
        const InfoBox('Oyuncular bu saatleri dolu görür. İstediğin zaman yeniden açabilirsin.'),
      ],
      under: NoteText('${widget.pitchName}, ${Formats.dayDate(widget.day.date)}'),
      busy: _action.busy,
      error: _action.error?.retryText,
      footer: PrimaryButton('Kapat', _close, busy: _action.busy),
    ),
  );
}
