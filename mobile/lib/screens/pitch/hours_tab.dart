import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/day_range.dart';
import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/week_text.dart';
import '../../models/booking_conflict.dart';
import '../../models/working_hours.dart';
import '../../providers/working_hours_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/fields/field_message.dart';
import '../../widgets/fields/month_calendar.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/pitch/day_hours_row.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/booking_conflicts.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';
import '../form_sender.dart';
import 'day_hours_sheet.dart';
import 'hours_form.dart';

/// Saha düzenle'nin Çalışma saatleri sekmesi (FR-16).
class HoursTab extends StatefulWidget {
  const HoursTab(this.provider, this.saved, this.guard, {super.key});

  final WorkingHoursProvider provider;

  /// Backend'deki son hâli.
  final WorkingHours saved;
  final EditGuard guard;

  @override
  State<HoursTab> createState() => _HoursTabState();
}

class _HoursTabState extends State<HoursTab> with FormSender {
  late final _form = HoursForm(widget.saved);
  final _anchors = FormAnchors(['validFrom', 'days']);
  final _button = GlobalKey();

  @override
  void initState() {
    super.initState();
    _form.addListener(_reportToGuard);
  }

  @override
  void didUpdateWidget(HoursTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.saved == oldWidget.saved) return;
    _form.saved = widget.saved;
    _reportToGuard();
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  /// Kayıtlı saatler `build` sırasında da değişir; o sırada haber verilemez.
  void _reportToGuard() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.guard.report(dirty: _form.hasChanges, busy: _form.busy);
  });

  Future<void> _selectDay(int day) async {
    if (_form.busy) return;
    final old = _form.hoursOf(day);
    final choice = await showDayHoursSheet(context, day, old);
    if (choice == null || !mounted) return;
    if (choice.everyDay) {
      _form.setHours(HoursForm.days, choice.hours);
    } else if (choice.hours != old) {
      _form.setHours([day], choice.hours);
    }
  }

  Future<void> _selectFrom() async {
    if (_form.busy) return;
    final today = Formats.today();
    final selected = await showAppSheet<DateTime>(
      context,
      (context) => SheetFrame('Başlangıç tarihi', [
        MonthCalendar(
          today,
          DayRange(_form.from ?? today),
          (day) => !day.isBefore(today),
          (range) => Navigator.pop(context, range.first),
        ),
      ]),
    );
    if (selected != null && mounted) _form.from = selected == today ? null : selected;
  }

  Future<void> _submit() => send(_form, () async {
    final week = _form.week;
    List<BookingConflict>? conflicts;
    final done = await _form.send(
      {'days': week == null ? 'Bütün günlerin saatini gir veya günü kapalı işaretle.' : null},
      () async {
        // Aynı saatleri göndermek o tarihe gereksiz bir kayıt eklerdi.
        if (!_form.hasChanges) return;
        try {
          await widget.provider.update(week!, _form.from);
        } on ApiError catch (error) {
          if (!error.hasCode('PITCH_HAS_BOOKINGS')) rethrow;
          conflicts = BookingConflict.listOf(error);
        }
      },
    );
    if (!mounted) return done;
    if (!done) {
      _anchors.showFirst(_form.errors);
    } else if (conflicts case final conflicts?) {
      await showBookingConflicts(
        context,
        'Çalışma saatleri değiştirilemedi',
        'Yeni saatlerin dışında kalan ${conflicts.length} kayıt var. '
            'Önce bunlar iptal edilmeli veya bitmeli:',
        conflicts,
      );
    } else {
      _form.clearEdits();
      AppStrip.info(context, 'Değişiklikler kaydedildi.', above: _button);
    }
    return done;
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) =>
        FormBody(bottomKey: _button, bottom: PrimaryButton('Kaydet', _submit, busy: _form.busy), [
          const NoteText(
            'Saatler tam saattir. Gece yarısından sonra kapanan günde kapanış, '
            'ertesi günün saatidir.',
          ),
          for (final (:from, :text) in WeekText.changes(widget.saved))
            InfoBox(
              '**${Formats.dateAt(from, today: Formats.today())} değişecek:** $text.',
              icon: LucideIcons.calendar,
            ),
          SelectField(
            key: _anchors.key('validFrom'),
            'Değişiklik ne zaman başlasın?',
            _form.from == null ? 'Bugün' : Formats.dayDate(_form.from!),
            _selectFrom,
            helper: 'Geçmiş günler değişmez.',
            error: _form.errors.of('validFrom'),
          ),
          _days(),
        ]),
  );

  Widget _days() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RowCard([
        for (final day in HoursForm.days)
          DayHoursRow(
            WeekText.day(day),
            _form.hoursOf(day),
            () => _selectDay(day),
            changed: _form.isChanged(day),
          ),
      ]),
      // Kısa ekranda yedi gün sığmaz; sayfa günlere değil hata yazısına kayar.
      FieldMessage(key: _anchors.key('days'), error: _form.errors.of('days')),
    ],
  );
}
