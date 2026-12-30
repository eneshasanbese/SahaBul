import 'package:flutter/widgets.dart';

import '../../core/booking_text.dart';
import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../models/booking_detail.dart';
import '../../providers/booking_detail_provider.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/sheets/reason_sheet.dart';

const _title = 'Rezervasyonu iptal et';
const _confirm = 'İptal et';

/// Oyuncuya iadeyi söyler (FR-41), işletmeye ve yöneticiye gerekçe yazdırır (FR-42).
///
/// Başarılı iptali [provider] ekrana yazar. İstek hata alıp pencere iptal edilmeden
/// kapandıysa rezervasyon yenilenir; bağlantı koptuğunda iptal gerçekleşmiş olabilir.
Future<void> showCancelSheet(
  BuildContext context,
  BookingDetailProvider provider,
  BookingDetail booking,
) async {
  var failed = false;
  Future<void> cancel({String? reason}) async {
    try {
      await provider.cancelBooking(reason: reason);
    } on AppError {
      failed = true;
      rethrow;
    }
  }

  final cancelled = await (booking.customer == null
      ? _showPlayerSheet(context, booking, cancel)
      : _showStaffSheet(context, booking, (reason) => cancel(reason: reason)));
  if (failed && !cancelled) provider.refresh();
}

Future<bool> _showPlayerSheet(
  BuildContext context,
  BookingDetail booking,
  Future<void> Function() onCancel,
) => showConfirmSheet(
  context,
  _title,
  '${booking.businessName} · ${booking.pitchName}\n'
      '${BookingText.day(booking)}, ${BookingText.hours(booking)}',
  _confirm,
  'Vazgeç',
  () async {
    await onCancel();
    return true;
  },
  extra: InfoBox(
    [
      'Ücretin tamamı, **${Formats.money(booking.price)}**, kartına iade edilir.',
      if (booking.ad != null) 'Açık ilanın kapanır; katılan oyunculara bildirim gider.',
    ].join(' '),
  ),
  errorText: _errorText,
);

Future<bool> _showStaffSheet(
  BuildContext context,
  BookingDetail booking,
  Future<void> Function(String reason) onCancel,
) => showReasonSheet(
  context,
  _title,
  '${booking.pitchName}, ${BookingText.day(booking)}, ${BookingText.hours(booking)}',
  _confirm,
  onCancel,
  hint: 'Neden iptal ediyorsun?',
  info: booking.customer?.enteredBy == null
      ? 'Oyuncuya ${Formats.money(booking.price)} iade edilir ve bildirim gider.'
      : 'Telefon rezervasyonunda uygulamadan iade yapılmaz.',
  errorText: _errorText,
);

String? _errorText(ApiError error) => switch (error.code) {
  'CANCEL_WINDOW_CLOSED' => BookingText.windowClosed,
  'MATCH_STARTED' => BookingText.matchStarted,
  _ => null,
};
