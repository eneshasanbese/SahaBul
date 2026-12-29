import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/password_reset_provider.dart';
import '../../repositories/auth_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/account/new_code_link.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/code_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/text/body_text.dart';
import '../../widgets/text/note_text.dart';
import '../form_sender.dart';
import 'step_scaffold.dart';

/// Ekran 3: Parola sıfırlama. Parola değişince `true` ile kapanır.
class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key});

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> with FormSender {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  late final _reset = PasswordResetProvider(AuthRepository(context.read<ApiClient>()));

  @override
  void dispose() {
    for (final controller in [_email, _code, _password]) {
      controller.dispose();
    }
    _reset.dispose();
    super.dispose();
  }

  Future<void> _requestCode() => send(_reset, () => _reset.requestCode(_email.text));

  Future<void> _requestNewCode() {
    _code.clear();
    return send(_reset, () => _reset.requestCode(_reset.email));
  }

  Future<void> _verify() => send(_reset, () => _reset.verify(_code.text));

  Future<void> _confirm() => send(_reset, () async {
    final changed = await _reset.confirm(_password.text);
    if (changed && mounted) context.pop(true);
    return changed;
  });

  @override
  Widget build(BuildContext context) => StepScaffold(
    _reset,
    titles: const ['Parolanı sıfırla', 'Kodu gir', 'Yeni parola belirle'],
    builder: (step) => switch (step) {
      1 => _emailStep(),
      2 => _codeStep(),
      _ => _passwordStep(),
    },
  );

  Widget _emailStep() =>
      FormBody(bottom: PrimaryButton('Kod gönder', _requestCode, busy: _reset.busy), [
        const BodyText('E-postanı yaz, sana 6 haneli bir kod gönderelim.'),
        AppField(
          'E-posta',
          _email,
          keyboard: TextInputType.emailAddress,
          error: _reset.errors.of('email'),
          onChanged: (_) => _reset.errors.clear('email'),
        ),
      ]);

  Widget _codeStep() =>
      FormBody(bottom: PrimaryButton('Kodu doğrula', _verify, busy: _reset.busy), [
        const InfoBox('Bu e-postayla doğrulanmış bir hesap varsa kod gönderildi.'),
        CodeField(
          _code,
          error: _reset.errors.of('code'),
          onChanged: (_) => _reset.errors.clear('code'),
        ),
        const NoteText('Kod 10 dakika geçerlidir. Gelmediyse spam klasörüne bak.'),
        NewCodeLink(_reset.countdown, _reset.busy ? null : _requestNewCode),
      ]);

  Widget _passwordStep() =>
      FormBody(bottom: PrimaryButton('Parolayı değiştir', _confirm, busy: _reset.busy), [
        const BodyText('Kod doğrulandı. Şimdi yeni parolanı yaz.'),
        PasswordField(
          'Yeni parola',
          _password,
          helper: 'En az 8 karakter, bir harf ve bir rakam',
          error: _reset.errors.of('password'),
          onChanged: (_) => _reset.errors.clear('password'),
        ),
        const NoteText('Parolan değişince açık oturumların hepsi kapanır.'),
      ]);
}
