import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_routes.dart';
import '../../providers/login_provider.dart';
import '../../providers/pending_invitation.dart';
import '../../providers/session_provider.dart';
import '../../repositories/auth_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/account/login_header.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/buttons/secondary_button_pair.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/text/app_link.dart';
import '../../widgets/text/centered_line.dart';
import '../../widgets/text/text_link.dart';
import '../form_sender.dart';

/// Ekran 1: Giriş.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.returnTo});

  /// Girişten sonra ilk ekranın üstünde açılacak adres.
  final String? returnTo;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with FormSender {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _bottomButtons = GlobalKey();
  late final _invitation = context.read<PendingInvitation>();
  late final _login = LoginProvider(
    AuthRepository(context.read<ApiClient>()),
    context.read<SessionProvider>(),
    _invitation,
    returnTo: widget.returnTo,
  );

  @override
  void initState() {
    super.initState();
    if (context.read<SessionProvider>().takeExpired()) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showInfo('Oturumun kapandı. Yeniden giriş yap.'),
      );
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _login.dispose();
    super.dispose();
  }

  void _showInfo(String text) {
    if (mounted) AppStrip.info(context, text, above: _bottomButtons);
  }

  Future<void> _submit() => send(_login, () => _login.submit(_email.text, _password.text));

  Future<void> _resetPassword() async {
    final changed = await context.push<bool>(AppRoutes.passwordReset);
    if (changed ?? false) _showInfo('Parolan değişti. Yeni parolanla giriş yap.');
  }

  /// Davet için giriş yapması gereken kişi, e-postası dolu olarak buraya döner (FR-67).
  Future<void> _openInvitation() async {
    final mustLogIn = await context.push<bool>(AppRoutes.invitation);
    if (!mounted || !(mustLogIn ?? false)) return;
    _email.text = _invitation.email ?? '';
    _password.clear();
    _login.errors.replaceAll(const {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListenableBuilder(
      listenable: _login,
      builder: (context, _) => FormBody(
        header: const LoginHeader(),
        bottomKey: _bottomButtons,
        bottom: SecondaryButtonPair(
          SecondaryButton('Davet kodum var', _openInvitation),
          SecondaryButton('Sahalara göz at', () => context.go(AppRoutes.pitches)),
        ),
        [
          AppField(
            'E-posta',
            _email,
            keyboard: TextInputType.emailAddress,
            error: _login.errors.of('email'),
            onChanged: (_) => _login.fieldChanged('email'),
          ),
          PasswordField(
            'Parola',
            _password,
            error: _login.errors.of('password'),
            onChanged: (_) => _login.fieldChanged('password'),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 13),
              child: AppLink('Parolamı unuttum', _resetPassword),
            ),
          ),
          PrimaryButton('Giriş yap', _submit, busy: _login.busy),
          CenteredLine(
            text: 'Hesabın yok mu?',
            link: TextLink('Kayıt ol', () => context.push(AppRoutes.registerThen(widget.returnTo))),
          ),
        ],
      ),
    ),
  );
}
