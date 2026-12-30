import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/action_state.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/formats.dart';
import '../../models/user_summary.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/user_card.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';
import 'user_texts.dart';

/// Kullanıcının hesabını açar. "Hesabı askıya al" seçilince `true` döndürür; onayını
/// ekran ister. Askıdaki hesabı [onReactivate] ile kendisi yeniden açar.
Future<bool> showUserSheet(
  BuildContext context,
  UserSummary user,
  Future<void> Function() onReactivate,
) async => await showAppSheet<bool>(context, (_) => _UserSheet(user, onReactivate)) ?? false;

class _UserSheet extends StatefulWidget {
  const _UserSheet(this.user, this.onReactivate);

  final UserSummary user;
  final Future<void> Function() onReactivate;

  @override
  State<_UserSheet> createState() => _UserSheetState();
}

class _UserSheetState extends State<_UserSheet> {
  final _action = ActionState();

  @override
  void dispose() {
    _action.dispose();
    super.dispose();
  }

  Future<void> _reactivate() async {
    final done = await _action.run(widget.onReactivate);
    if (done && mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) => switch (widget.user.suspendedAt) {
    null => _active(),
    final suspendedAt => ListenableBuilder(
      listenable: _action,
      builder: (_, _) => _suspended(suspendedAt),
    ),
  };

  Widget _active() => SheetFrame(widget.user.fullName, [
    _summary(
      widget.user.email,
      action: AppRow(
        LucideIcons.lock,
        'Hesabı askıya al',
        kind: AppRowKind.danger,
        onTap: () => Navigator.pop(context, true),
      ),
    ),
  ]);

  Widget _suspended(DateTime suspendedAt) {
    final day = Formats.dateAt(Formats.turkey(suspendedAt), today: Formats.today());
    return SheetFrame(
      widget.user.fullName,
      [
        _summary('${widget.user.email} · $day askıya alındı'),
        InfoBox(UserTexts.reactivate(widget.user)),
      ],
      busy: _action.busy,
      error: _action.error?.retryText,
      footer: PrimaryButton('Hesabı yeniden aç', _reactivate, busy: _action.busy),
    );
  }

  /// Uzun e-posta kısa ekranda taşmasın diye pencereyle kayar; başlığın altında sabit
  /// durmaz.
  Widget _summary(String note, {Widget? action}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [NoteText(note), UserTags(widget.user, inSheet: true), ?action],
  );
}
