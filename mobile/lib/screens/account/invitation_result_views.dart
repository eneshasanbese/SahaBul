import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/formats.dart';
import '../../models/invitation.dart';
import '../../providers/invitation_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/record_row.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/body_text.dart';

/// Davetin neden kabul edilemediği; formun yerine çizilir.
class InvitationResultView extends StatelessWidget {
  const InvitationResultView(this.result, {super.key, required this.onLogIn});

  final InvitationResult result;

  /// Oyuncu hesabı olan kişinin girişe gitmesi.
  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) => switch (result) {
    InvitationRefused(:final refusal) => _refusal(context, refusal),
    InvitationBlocked(:final blockers) => FormBody(bottom: _okButton(context), [
      const BodyText('**Daveti henüz kabul edemezsin.** Önce bunların bitmesi gerekiyor:'),
      for (final blocker in blockers) _record(blocker),
    ]),
  };

  static PrimaryButton _okButton(BuildContext context) =>
      PrimaryButton('Tamam', () => Navigator.maybePop(context));

  Widget _refusal(BuildContext context, InvitationRefusal refusal) {
    final (icon, title) = switch (refusal) {
      InvitationRefusal.loginRequired => (LucideIcons.logIn, 'Önce giriş yap'),
      InvitationRefusal.full => (LucideIcons.users, 'Kontenjan doldu'),
      _ => (LucideIcons.userX, 'Daveti kabul edemezsin'),
    };
    final text = switch (refusal) {
      InvitationRefusal.loginRequired =>
        'Bu e-postayla oyuncu hesabın var. Giriş yapınca davete buradan devam edersin.',
      InvitationRefusal.full => 'Aranan çalışan sayısı tamamlandı. Hesabında bir şey değişmedi.',
      InvitationRefusal.owner =>
        'Bu e-postayla işletme hesabın var. İşletme hesabı çalışan olamaz.',
      InvitationRefusal.admin => 'Yönetici hesabı çalışan olamaz.',
      InvitationRefusal.working =>
        'Zaten bir işletmede çalışıyorsun. Önce oradan ayrılman gerekiyor.',
      InvitationRefusal.accountSuspended => 'Hesabın askıya alındı.',
      InvitationRefusal.unavailable =>
        'Bu davet şu an kabul edilemez. Davet eden işletmeyle görüş.',
    };
    return StatusView(
      icon,
      title,
      text,
      button: refusal == InvitationRefusal.loginRequired
          ? PrimaryButton('Giriş yap', onLogIn)
          : _okButton(context),
    );
  }

  Widget _record(InvitationBlocker blocker) {
    final (icon, title) = switch (blocker.type) {
      BlockerType.hold => (LucideIcons.clock, 'Ayırdığın saat'),
      BlockerType.booking => (LucideIcons.calendar, 'Gelecek rezervasyon'),
      BlockerType.ad => (LucideIcons.users, 'Açık ilan'),
      BlockerType.joinRequest => (LucideIcons.mail, 'Cevaplanmamış istek'),
      BlockerType.participation => (LucideIcons.userCheck, 'Katılacağın maç'),
    };
    return RecordRow(
      icon,
      title,
      [
        blocker.businessName,
        blocker.pitchName,
        Formats.shortDateTime(Formats.turkey(blocker.startsAt)),
      ].join(' · '),
    );
  }
}
