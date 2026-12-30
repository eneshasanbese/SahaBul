import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/form_errors.dart';
import '../cards/info_box.dart';
import '../fields/app_text_area.dart';
import 'confirm_sheet.dart';

/// Gerekçe yazılmadan onaylanmayan tehlikeli işlemin penceresi; işlem yapıldıysa
/// `true` döndürür.
///
/// [onConfirm], baştaki ve sondaki boşluğu atılmış gerekçeyi alır. [info], gerekçe
/// alanının altındaki bilgi kutusudur.
Future<bool> showReasonSheet(
  BuildContext context,
  String title,
  String text,
  String confirmLabel,
  Future<void> Function(String reason) onConfirm, {
  required String hint,
  required String info,
  String? Function(ApiError error)? errorText,
}) {
  final errors = FormErrors();
  var reason = '';
  return showConfirmSheet(
    context,
    title,
    text,
    confirmLabel,
    'Vazgeç',
    () async {
      if (reason.isEmpty) {
        errors.set('reason', 'Gerekçeyi yaz.');
        return false;
      }
      try {
        await onConfirm(reason);
        return true;
      } on ApiError catch (error) {
        if (!error.fieldErrors.containsKey('reason')) rethrow;
        errors.addAll(error.fieldErrors);
        return false;
      }
    },
    errorText: errorText,
    extra: _ReasonField(errors, hint, info, (text) {
      errors.clear('reason');
      reason = text.trim();
    }),
  );
}

/// Gerekçe alanı ve bilgi kutusu.
class _ReasonField extends StatefulWidget {
  const _ReasonField(this.errors, this.hint, this.info, this.onChanged);

  final FormErrors errors;
  final String hint;
  final String info;
  final ValueChanged<String> onChanged;

  @override
  State<_ReasonField> createState() => _ReasonFieldState();
}

class _ReasonFieldState extends State<_ReasonField> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      ListenableBuilder(
        listenable: widget.errors,
        builder: (_, _) => AppTextArea(
          'Gerekçe',
          _reason,
          500,
          hint: widget.hint,
          error: widget.errors.of('reason'),
          onChanged: widget.onChanged,
        ),
      ),
      InfoBox(widget.info),
    ],
  );
}
