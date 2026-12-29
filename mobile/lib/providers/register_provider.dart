import '../core/countdown.dart';
import '../core/field_rules.dart';
import '../core/step_form_provider.dart';
import '../models/registration_form.dart';
import '../repositories/auth_repository.dart';
import 'session_provider.dart';

/// Kayıt: 1. adımda bilgiler, 2. adımda e-postadaki kod.
class RegisterProvider extends StepFormProvider {
  RegisterProvider(this._auth, this._session, {this.returnTo})
    : super(const {'fullName': 1, 'email': 1, 'phone': 1, 'password': 1, 'code': 2});

  final AuthRepository _auth;
  final SessionProvider _session;
  final String? returnTo;

  /// Yeni kod istenebilmesine kalan süre.
  final countdown = Countdown();

  /// Son gönderilen form; kod onunla doğrulanır.
  late RegistrationForm _form;

  String get email => _form.email;

  Future<bool> submit(RegistrationForm form) {
    _form = form;
    return send({
      'fullName': FieldRules.name(form.fullName),
      'email': FieldRules.email(form.email),
      'phone': FieldRules.phone(form.phone),
      'password': FieldRules.newPassword(form.password),
    }, _register);
  }

  /// Aynı formla yeni kod ister.
  Future<bool> requestCode() => send(const {}, _register);

  Future<bool> verify(String code) => send({'code': FieldRules.code(code)}, () async {
    final opened = await _auth.verifyRegistration(_form.email, code, _form.password);
    await _session.open(opened.token, opened.user, returnTo: returnTo);
  });

  Future<void> _register() async {
    final seconds = await _auth.register(_form);
    if (disposed) return;
    countdown.start(seconds);
    openStep(2);
  }

  @override
  void dispose() {
    countdown.dispose();
    super.dispose();
  }
}
