import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../models/registration_form.dart';
import '../../models/session_user.dart';
import '../../providers/register_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/auth_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/account/new_code_link.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/code_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/fields/segmented_picker.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/text/body_text.dart';
import '../../widgets/text/note_text.dart';
import 'step_scaffold.dart';
import '../form_sender.dart';

/// Ekran 2: Kayıt.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.returnTo});

  /// Kayıt tamamlanınca ilk ekranın üstünde açılacak adres.
  final String? returnTo;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with FormSender {
  static const _roles = [UserRole.player, UserRole.owner];

  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  UserRole _role = UserRole.player;
  late final _register = RegisterProvider(
    AuthRepository(context.read<ApiClient>()),
    context.read<SessionProvider>(),
    returnTo: widget.returnTo,
  );

  @override
  void dispose() {
    for (final controller in [_fullName, _email, _phone, _password, _code]) {
      controller.dispose();
    }
    _register.dispose();
    super.dispose();
  }

  Future<void> _submit() => _send(
    () => _register.submit(
      RegistrationForm(
        role: _role,
        fullName: _fullName.text,
        email: _email.text,
        phone: _phone.phone,
        password: _password.text,
      ),
    ),
  );

  Future<void> _requestCode() {
    _code.clear();
    return _send(_register.requestCode);
  }

  Future<void> _verify() => _send(() => _register.verify(_code.text));

  Future<void> _send(Future<bool> Function() request) => send(
    _register,
    request,
    errorText: (ApiError error) => error.code == 'EMAIL_NOT_SENT' ? 'Kod gönderilemedi.' : null,
  );

  @override
  Widget build(BuildContext context) => StepScaffold(
    _register,
    titles: const ['Kayıt ol', 'E-postanı doğrula'],
    builder: (step) => step == 1 ? _details() : _verification(),
  );

  Widget _details() {
    final errors = _register.errors;
    return FormBody(bottom: PrimaryButton('Devam et', _submit, busy: _register.busy), [
      SegmentedPicker(
        [for (final role in _roles) role.label],
        _roles.indexOf(_role),
        (index) => setState(() => _role = _roles[index]),
      ),
      AppField(
        'Ad soyad',
        _fullName,
        error: errors.of('fullName'),
        onChanged: (_) => errors.clear('fullName'),
      ),
      AppField(
        'E-posta',
        _email,
        keyboard: TextInputType.emailAddress,
        error: errors.of('email'),
        onChanged: (_) => errors.clear('email'),
      ),
      PhoneField(_phone, error: errors.of('phone'), onChanged: (_) => errors.clear('phone')),
      PasswordField(
        'Parola',
        _password,
        helper: 'En az 8 karakter, bir harf ve bir rakam',
        error: errors.of('password'),
        onChanged: (_) => errors.clear('password'),
      ),
      if (_role == UserRole.owner)
        const InfoBox('İşletme bilgilerini kayıttan sonra başvuru formunda yazarsın.'),
    ]);
  }

  Widget _verification() =>
      FormBody(bottom: PrimaryButton('Doğrula', _verify, busy: _register.busy), [
        BodyText('6 haneli kodu **${_register.email}** adresine gönderdik.'),
        CodeField(
          _code,
          error: _register.errors.of('code'),
          onChanged: (_) => _register.errors.clear('code'),
        ),
        const NoteText('Kod 10 dakika geçerlidir. Gelmediyse spam klasörüne bak.'),
        NewCodeLink(_register.countdown, _register.busy ? null : _requestCode),
      ]);
}
