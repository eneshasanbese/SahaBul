import 'package:flutter/widgets.dart';

import '../../core/booking_text.dart';
import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/form_provider.dart';
import '../../models/booking_detail.dart';
import '../../providers/booking_detail_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/fields/star_picker.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// Oyuncunun oynadığı maça puan ve yorum yazdırır (FR-45).
///
/// Başarılı değerlendirmeyi [provider] ekrana yazar. İstek hata alıp pencere
/// gönderilmeden kapandıysa rezervasyon yenilenir; bağlantı koptuğunda değerlendirme
/// kaydedilmiş olabilir.
Future<void> showReviewSheet(
  BuildContext context,
  BookingDetailProvider provider,
  BookingDetail booking,
) async {
  var failed = false;
  Future<void> send(int rating, String comment) async {
    try {
      await provider.review(rating, comment);
    } on AppError {
      failed = true;
      rethrow;
    }
  }

  final sent = await showAppSheet<bool>(context, (_) => _ReviewSheet(booking, send)) ?? false;
  if (failed && !sent) provider.refresh();
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet(this.booking, this.onSend);

  final BookingDetail booking;
  final Future<void> Function(int rating, String comment) onSend;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _form = FormProvider();
  final _comment = TextEditingController();
  int? _rating;

  @override
  void dispose() {
    _form.dispose();
    _comment.dispose();
    super.dispose();
  }

  void _selectRating(int rating) {
    setState(() => _rating = rating);
    _form.errors.clear('rating');
  }

  Future<void> _send() async {
    final rating = _rating;
    final comment = _comment.text.trim();
    final sent = await _form.send({
      'rating': rating == null ? 'Puan seç.' : null,
      'comment': comment.isEmpty ? 'Yorumunu yaz.' : null,
    }, () => widget.onSend(rating!, comment));
    if (sent && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) => SheetFrame(
      'Değerlendir',
      [
        NoteText(
          '${widget.booking.businessName} · ${widget.booking.pitchName}, '
          '${BookingText.day(widget.booking)}',
        ),
        StarPicker('Puanın', _rating, _selectRating, error: _form.errors.of('rating')),
        AppTextArea(
          'Yorumun',
          _comment,
          500,
          error: _form.errors.of('comment'),
          onChanged: (_) => _form.errors.clear('comment'),
        ),
        const NoteText('Gönderdikten sonra değiştiremezsin.'),
      ],
      busy: _form.busy,
      error: _form.failure?.retryText,
      footer: PrimaryButton('Gönder', _send, busy: _form.busy),
    ),
  );
}
