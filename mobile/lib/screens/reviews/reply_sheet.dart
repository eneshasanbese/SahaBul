import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/form_provider.dart';
import '../../core/view_state.dart';
import '../../models/pitch_review.dart';
import '../../providers/pitch_reviews_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/quote_box.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';

/// [review]'a cevap yazdırır (FR-47). [asBusiness], cevabın işletme adıyla
/// görüneceğini söyler.
///
/// Yorum bu arada kaldırıldıysa pencere kapanır, liste yenilenir ve nedeni yazar.
/// İstek hata alıp pencere gönderilmeden kapandıysa liste yenilenir; bağlantı
/// koptuğunda cevap kaydedilmiş olabilir.
Future<void> showReplySheet(
  BuildContext context,
  PitchReviewsProvider provider,
  PitchReview review, {
  required bool asBusiness,
}) async {
  var failed = false;
  var removed = false;
  Future<void> send(String text) async {
    try {
      await provider.reply(review.id, text);
    } on AppError catch (error) {
      failed = true;
      removed = error.notFound;
      if (!removed) rethrow;
    }
  }

  final closedBySend = await showAppSheet<bool>(
    context,
    (_) => _ReplySheet(review, send, asBusiness: asBusiness),
  );
  final sent = (closedBySend ?? false) && !removed;
  if (!failed || sent) return;
  await provider.refresh();
  if (removed && provider.state is! ErrorState && context.mounted) {
    AppStrip.info(context, 'Yorum kaldırıldığı için cevap yazılamaz.');
  }
}

class _ReplySheet extends StatefulWidget {
  const _ReplySheet(this.review, this.onSend, {required this.asBusiness});

  final PitchReview review;
  final Future<void> Function(String text) onSend;
  final bool asBusiness;

  @override
  State<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<_ReplySheet> {
  final _form = FormProvider();
  final _text = TextEditingController();

  @override
  void dispose() {
    _form.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    final done = await _form.send({
      'text': text.isEmpty ? 'Cevabını yaz.' : null,
    }, () => widget.onSend(text));
    if (done && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) => SheetFrame(
      'Cevap yaz',
      [
        QuoteBox(widget.review.authorName, widget.review.comment),
        AppTextArea(
          'Cevabın',
          _text,
          500,
          error: _form.errors.of('text'),
          onChanged: (_) => _form.errors.clear('text'),
        ),
        if (widget.asBusiness)
          const InfoBox('Cevabın, işletme adıyla ve "İşletme" etiketiyle görünür.'),
      ],
      busy: _form.busy,
      error: _form.failure?.retryText,
      footer: PrimaryButton('Gönder', _send, busy: _form.busy),
    ),
  );
}
