import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../providers/staff_provider.dart';
import '../../widgets/buttons/icon_link.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/row_form.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';
import 'invite_form.dart';
import 'invite_row.dart';

/// Çalışan davet eder (FR-13); kodu gönderilemeyen kişi sayısını döndürür.
///
/// Giden daveti [staff] ekrana yazar. Hata alan pencere gönderilmeden kapandıysa liste
/// yenilenir; bağlantı koptuğunda davet kaydedilmiş olabilir.
Future<int> showInviteSheet(BuildContext context, StaffProvider staff) async {
  var failed = false;
  final unsentCount = await showAppSheet<int>(
    context,
    (_) => _InviteSheet(staff, onFailed: () => failed = true),
  );
  if (failed && unsentCount == null && context.mounted) staff.refresh();
  return unsentCount ?? 0;
}

class _InviteSheet extends StatefulWidget {
  const _InviteSheet(this.staff, {required this.onFailed});

  final StaffProvider staff;

  /// İstek hata aldı; telefondaki kontrole takılan form sayılmaz.
  final VoidCallback onFailed;

  @override
  State<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<_InviteSheet> {
  late final InviteForm _form;
  final _anchors = FormAnchors([InviteForm.countField]);

  @override
  void initState() {
    super.initState();
    _form = InviteForm(widget.staff);
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final sent = await _form.submit();
    if (!mounted) return;
    if (sent) return Navigator.pop(context, _form.unsentCount);
    if (_form.action.error != null) widget.onFailed();
    _showFirstError();
  }

  void _showFirstError() {
    if (_form.errors.of(InviteForm.countField) != null) {
      return _anchors.show(InviteForm.countField);
    }
    final row = _form.rows.where((row) => row.hasError).firstOrNull;
    row?.anchors.showFirst(row.errors);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) => AbsorbPointer(
      absorbing: _form.busy,
      child: SheetFrame(
        'Çalışan davet et',
        _parts(),
        fullHeight: true,
        busy: _form.busy,
        error: _form.failureText,
        footer: PrimaryButton('Daveti gönder', _submit, busy: _form.busy),
      ),
    ),
  );

  List<Widget> _parts() => [
    const NoteText(
      'Her kişiye 6 haneli kod gider; davet 7 gün geçerlidir. İlk kabul edenler, aradığın sayı '
      'dolana kadar çalışan olur.',
    ),
    AppField(
      key: _anchors.key(InviteForm.countField),
      'Kaç çalışan arıyorsun?',
      _form.wantedCount,
      keyboard: TextInputType.number,
      formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
      error: _form.errors.of(InviteForm.countField),
      onChanged: (_) => _form.errors.clear(InviteForm.countField),
    ),
    for (final (index, row) in _form.rows.indexed) _person(row, index + 1),
    if (_form.canAddRow)
      Align(
        alignment: Alignment.centerLeft,
        child: IconLink(LucideIcons.plus, 'Kişi ekle', _form.addRow),
      ),
  ];

  Widget _person(InviteRow row, int number) => RowForm(key: ObjectKey(row), '$number. kişi', [
    AppField(
      key: row.anchors.key(InviteRow.nameField),
      'Ad soyad',
      row.name,
      error: row.errors.of(InviteRow.nameField),
      onChanged: (_) => row.errors.clear(InviteRow.nameField),
    ),
    AppField(
      key: row.anchors.key(InviteRow.emailField),
      'E-posta',
      row.email,
      hint: 'ad@ornek.com',
      keyboard: TextInputType.emailAddress,
      error: row.errors.of(InviteRow.emailField),
      onChanged: (_) => row.errors.clear(InviteRow.emailField),
    ),
  ], onRemove: _form.canRemoveRow ? () => _form.removeRow(row) : null);
}
