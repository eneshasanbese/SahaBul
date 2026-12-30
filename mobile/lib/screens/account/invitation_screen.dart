import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/invitation_provider.dart';
import '../../providers/pending_invitation.dart';
import '../../providers/session_provider.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/invitation_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/code_field.dart';
import '../../widgets/fields/field_label.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/text/body_text.dart';
import '../../widgets/text/inner_header.dart';
import '../form_sender.dart';
import 'invitation_result_views.dart';
import 'step_scaffold.dart';

/// Ekran 4: Daveti kabul et (FR-67). Kişinin önce giriş yapması gerekiyorsa `true` ile
/// kapanır; e-postası ve kodu `PendingInvitation`'dadır.
class InvitationScreen extends StatefulWidget {
  const InvitationScreen({super.key});

  @override
  State<InvitationScreen> createState() => _InvitationScreenState();
}

class _InvitationScreenState extends State<InvitationScreen> with FormSender {
  static const _title = 'Daveti kabul et';
  static const _accept = 'Çalışan olarak katıl';

  final _email = TextEditingController();
  final _code = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  late final InvitationProvider _invitation;
  late final PendingInvitation _pending;

  /// Ekran açılırken belirlenir; oturum sonradan değişse de aynı form kalır.
  late final bool _isPlayer;

  @override
  void initState() {
    super.initState();
    final api = context.read<ApiClient>();
    final session = context.read<SessionProvider>();
    _invitation = InvitationProvider(InvitationRepository(api), AuthRepository(api), session);
    _pending = context.read<PendingInvitation>();
    final user = session.user;
    _isPlayer = user != null;
    if (user != null) _code.text = _pending.take(user.email) ?? '';
  }

  @override
  void dispose() {
    for (final controller in [_email, _code, _phone, _password]) {
      controller.dispose();
    }
    _invitation.dispose();
    super.dispose();
  }

  Future<void> _verify() => send(_invitation, () => _invitation.verify(_email.text, _code.text));

  Future<void> _acceptAsGuest() =>
      send(_invitation, () => _invitation.accept(_phone.phone, _password.text));

  Future<void> _acceptAsPlayer() => send(_invitation, () => _invitation.acceptAsPlayer(_code.text));

  void _logIn() {
    _pending.keep(_invitation.email, _invitation.code);
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _invitation,
    builder: (_, _) {
      if (_invitation.result case final result?) {
        return _page(InvitationResultView(result, onLogIn: _logIn));
      }
      if (_isPlayer) {
        return PopScope(canPop: !_invitation.busy, child: _page(_playerForm()));
      }
      return StepScaffold(
        _invitation,
        titles: const [_title, _title],
        builder: (step) => step == 1 ? _codeStep() : _accountStep(),
      );
    },
  );

  Widget _page(Widget body) => Scaffold(
    body: Column(
      children: [
        const InnerHeader(_title),
        Expanded(child: body),
      ],
    ),
  );

  Widget _playerForm() =>
      FormBody(bottom: PrimaryButton(_accept, _acceptAsPlayer, busy: _invitation.busy), [
        const BodyText('Davet e-postasındaki kodu gir.'),
        _codeField(),
        const InfoBox(
          'Kabul edince hesabın çalışan hesabına döner. Parolan değişmez, yeniden giriş yaparsın.',
        ),
      ]);

  Widget _codeStep() =>
      FormBody(bottom: PrimaryButton('Devam et', _verify, busy: _invitation.busy), [
        const BodyText('Davet e-postasındaki kodu gir.'),
        AppField(
          'E-posta',
          _email,
          keyboard: TextInputType.emailAddress,
          error: _invitation.errors.of('email'),
          onChanged: (_) => _invitation.errors.clear('email'),
        ),
        _codeField(),
      ]);

  Widget _accountStep() {
    final asksPhone = _invitation.asksPhone;
    return FormBody(bottom: PrimaryButton(_accept, _acceptAsGuest, busy: _invitation.busy), [
      BodyText(
        asksPhone
            ? 'Kod doğrulandı. Şimdi telefonunu ve parolanı yaz.'
            : 'Kod doğrulandı. Şimdi yeni parolanı yaz.',
      ),
      if (asksPhone)
        PhoneField(
          _phone,
          error: _invitation.errors.of('phone'),
          onChanged: (_) => _invitation.errors.clear('phone'),
        ),
      PasswordField(
        asksPhone ? 'Parola' : 'Yeni parola',
        _password,
        helper: 'En az 8 karakter, bir harf ve bir rakam',
        error: _invitation.errors.of('password'),
        onChanged: (_) => _invitation.errors.clear('password'),
      ),
    ]);
  }

  Widget _codeField() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const FieldLabel('Davet kodu'),
      CodeField(
        _code,
        error: _invitation.errors.of('code'),
        onChanged: (_) => _invitation.errors.clear('code'),
      ),
    ],
  );
}
