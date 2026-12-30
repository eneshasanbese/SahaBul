import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/staff.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/invitation_tags.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// Kişi penceresinin sonucu: gönderilen yeni kod veya [cancel], iptalin seçilmesi.
typedef RecipientSheetResult = ({bool cancel, ResendResult? resent});

/// Davet edilen kişiyle yapılabilecek işler. İptalin onay penceresini ekran açar.
///
/// [deadline], davetin bitişidir: "29 Aralık'a kadar". Bir şey yapılmadan kapanan
/// pencere `null` döndürür.
Future<RecipientSheetResult?> showRecipientSheet(
  BuildContext context,
  InvitationRecipient recipient,
  String deadline,
  Future<ResendResult> Function() onResend,
) => showAppSheet(context, (_) => _RecipientSheet(recipient, deadline, onResend));

class _RecipientSheet extends StatefulWidget {
  const _RecipientSheet(this.recipient, this.deadline, this.onResend);

  final InvitationRecipient recipient;
  final String deadline;
  final Future<ResendResult> Function() onResend;

  @override
  State<_RecipientSheet> createState() => _RecipientSheetState();
}

class _RecipientSheetState extends State<_RecipientSheet> {
  bool _sending = false;

  Future<void> _resend() async {
    setState(() => _sending = true);
    final result = await widget.onResend();
    if (mounted) Navigator.pop(context, (cancel: false, resent: result));
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    widget.recipient.fullName,
    [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppRow(
            LucideIcons.mail,
            'Yeni kod gönder',
            kind: AppRowKind.noArrow,
            busy: _sending,
            onTap: _resend,
          ),
          AppRow(
            LucideIcons.x,
            'Daveti iptal et',
            kind: AppRowKind.danger,
            onTap: _sending ? null : () => Navigator.pop(context, (cancel: true, resent: null)),
          ),
        ],
      ),
    ],
    under: NoteText(
      [
        widget.recipient.email,
        recipientTag(widget.recipient.status).text,
        widget.deadline,
      ].join(' · '),
    ),
    busy: _sending,
  );
}
