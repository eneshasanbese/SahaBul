import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/form_provider.dart';
import '../../models/complaint.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/fields/field_message.dart';
import '../../widgets/layout/lined_column.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/option_row.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// Şikâyet et penceresinin nasıl kapandığı.
enum ComplaintSheetEnd {
  /// Hiç istek gitmedi.
  untouched,
  sent,

  /// İçerik bu arada kaldırıldı veya artık görünmüyor.
  contentGone,

  /// Son istek hata aldı; şikâyet yine de kaydedilmiş olabilir.
  failed,
}

typedef SendComplaint = Future<void> Function(ComplaintReason reason, String? description);

/// Neden ve isteğe bağlı açıklama alıp [send] ile gönderir (FR-62).
///
/// İçerik artık yoksa veya çalışanın işletme sahibi askıdaysa hata göstermeden kapanır.
Future<ComplaintSheetEnd> showComplaintSheet(BuildContext context, SendComplaint send) async {
  var end = ComplaintSheetEnd.untouched;
  Future<void> trySend(ComplaintReason reason, String? description) async {
    try {
      await send(reason, description);
      end = ComplaintSheetEnd.sent;
    } on AppError catch (error) {
      end = error.notFound ? ComplaintSheetEnd.contentGone : ComplaintSheetEnd.failed;
      if (!error.notFound && !error.ownerSuspended) rethrow;
    }
  }

  await showAppSheet<void>(context, (_) => _ComplaintSheet(trySend));
  return end;
}

class _ComplaintSheet extends StatefulWidget {
  const _ComplaintSheet(this.onSend);

  final SendComplaint onSend;

  @override
  State<_ComplaintSheet> createState() => _ComplaintSheetState();
}

class _ComplaintSheetState extends State<_ComplaintSheet> {
  final _form = FormProvider();
  final _description = TextEditingController();
  ComplaintReason? _reason;

  @override
  void dispose() {
    _form.dispose();
    _description.dispose();
    super.dispose();
  }

  void _select(ComplaintReason reason) {
    if (_form.busy) return;
    setState(() => _reason = reason);
    _form.errors.clear('reason');
  }

  Future<void> _send() async {
    final reason = _reason;
    final description = _description.text.trim();
    final done = await _form.send({
      'reason': reason == null ? 'Bir neden seç.' : null,
    }, () => widget.onSend(reason!, description.isEmpty ? null : description));
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) => SheetFrame(
      'Şikâyet et',
      [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinedColumn([
              for (final reason in ComplaintReason.values)
                OptionRow(reason.label, reason == _reason, () => _select(reason)),
            ]),
            FieldMessage(error: _form.errors.of('reason')),
          ],
        ),
        AppTextArea(
          'Açıklama (isteğe bağlı)',
          _description,
          300,
          hint: 'Yazmak istersen…',
          error: _form.errors.of('description'),
          onChanged: (_) => _form.errors.clear('description'),
        ),
      ],
      under: const NoteText('Neden şikâyet ediyorsun?'),
      aboveChildren: 4,
      gap: 8,
      busy: _form.busy,
      error: _form.failure?.retryText,
      footer: PrimaryButton('Şikâyet et', _send, busy: _form.busy),
    ),
  );
}
