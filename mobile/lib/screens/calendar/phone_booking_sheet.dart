import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/field_rules.dart';
import '../../core/form_provider.dart';
import '../../core/slot_text.dart';
import '../../models/calendar.dart';
import '../../providers/calendar_day_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// Boş saate telefonla alınan rezervasyonu girer (FR-30).
Future<void> showPhoneBookingSheet(
  BuildContext context,
  CalendarDayProvider provider,
  String pitchName,
  CalendarSlot slot,
) async {
  await showAppSheet<void>(context, (_) => _PhoneBookingSheet(provider, pitchName, slot));
  if (context.mounted) await provider.afterSheet();
}

class _PhoneBookingSheet extends StatefulWidget {
  const _PhoneBookingSheet(this.provider, this.pitchName, this.slot);

  final CalendarDayProvider provider;
  final String pitchName;
  final CalendarSlot slot;

  @override
  State<_PhoneBookingSheet> createState() => _PhoneBookingSheetState();
}

class _PhoneBookingSheetState extends State<_PhoneBookingSheet> {
  final _form = FormProvider();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  /// Cevabı gelmeyen bir deneme oldu; rezervasyon kaydolmuş olabilir.
  bool _answerLost = false;

  @override
  void dispose() {
    _form.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final phone = _phone.phone;
    final saved = await _form.send(
      {'customerName': FieldRules.customerName(name), 'customerPhone': FieldRules.phone(phone)},
      () => widget.provider.addPhoneBooking(
        widget.slot.startsAt,
        customerName: name,
        customerPhone: phone,
        answerLost: _answerLost,
      ),
    );
    if (!mounted) return;
    final failure = _form.failure;
    if (saved || (failure?.ownerSuspended ?? false)) return Navigator.pop(context);
    if (failure is ConnectionError || failure is ServerError) _answerLost = true;
  }

  String? get _errorText => switch (_form.failure) {
    null => null,
    ApiError(code: 'SLOT_TAKEN') => SlotText.taken,
    ApiError(code: 'SLOT_NOT_BOOKABLE') => SlotText.notBookable,
    ApiError(code: 'PITCH_NOT_PUBLISHED') => SlotText.notPublished,
    ApiError(code: 'PRICES_MISSING') => SlotText.pricesMissing,
    final error => error.retryText,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) => SheetFrame(
      'Telefon rezervasyonu',
      [
        AppField(
          'Müşterinin adı soyadı',
          _name,
          keyboard: TextInputType.name,
          error: _form.errors.of('customerName'),
          onChanged: (_) => _form.errors.clear('customerName'),
        ),
        PhoneField(
          _phone,
          label: 'Müşterinin telefonu',
          error: _form.errors.of('customerPhone'),
          onChanged: (_) => _form.errors.clear('customerPhone'),
        ),
        InfoBox(
          'Tutar **${SlotText.price(widget.slot)}**, tesiste ödenir. '
          'Rezervasyon bu fiyatla kaydedilir.',
        ),
      ],
      under: NoteText('${widget.pitchName}, ${SlotText.time(widget.slot)}'),
      busy: _form.busy,
      error: _errorText,
      footer: PrimaryButton('Rezervasyonu kaydet', _save, busy: _form.busy),
    ),
  );
}
