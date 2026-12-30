import 'package:flutter/widgets.dart';

import '../../core/action_state.dart';
import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../buttons/primary_button.dart';
import '../text/app_link.dart';
import '../text/body_text.dart';
import 'app_sheet.dart';
import 'sheet_frame.dart';

/// İşlemden önce onay ister; işlem yapıldıysa `true` döndürür.
///
/// Açıklaması olmayan pencerede [text] boştur.
///
/// [onConfirm] `false` döndürürse pencere açık kalır. Yazı alanı olan [extra]'nın
/// `controller`'ı kendi durumunda olmalıdır. [errorText] koda özel yazıyı verir,
/// `null` ise genel yazı çıkar.
Future<bool> showConfirmSheet(
  BuildContext context,
  String title,
  String text,
  String confirmLabel,
  String cancelLabel,
  Future<bool> Function() onConfirm, {
  bool danger = true,
  Widget? extra,
  String? Function(ApiError error)? errorText,
}) async {
  final done = await showAppSheet<bool>(
    context,
    (_) => _ConfirmSheet(
      title: title,
      text: text,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      onConfirm: onConfirm,
      danger: danger,
      extra: extra,
      errorText: errorText,
    ),
  );
  return done ?? false;
}

class _ConfirmSheet extends StatefulWidget {
  const _ConfirmSheet({
    required this.title,
    required this.text,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    required this.danger,
    required this.extra,
    required this.errorText,
  });

  final String title;
  final String text;
  final String confirmLabel;
  final String cancelLabel;
  final Future<bool> Function() onConfirm;
  final bool danger;
  final Widget? extra;
  final String? Function(ApiError error)? errorText;

  @override
  State<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends State<_ConfirmSheet> {
  final _action = ActionState();

  @override
  void dispose() {
    _action.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    var done = false;
    final succeeded = await _action.run(() async => done = await widget.onConfirm());
    if (succeeded && done && mounted) Navigator.pop(context, true);
  }

  String? get _errorText => switch (_action.error) {
    null => null,
    final ApiError error => widget.errorText?.call(error) ?? error.retryText,
    final error => error.retryText,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _action,
    builder: (_, _) => SheetFrame(
      widget.title,
      [if (widget.text.isNotEmpty) BodyText(widget.text), ?widget.extra],
      busy: _action.busy,
      error: _errorText,
      footer: Column(
        spacing: 4,
        children: [
          PrimaryButton(widget.confirmLabel, _confirm, danger: widget.danger, busy: _action.busy),
          AppLink(widget.cancelLabel, () => Navigator.maybePop(context), minHeight: 44),
        ],
      ),
    ),
  );
}
