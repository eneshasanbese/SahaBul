import '../core/countdown.dart';
import '../core/field_rules.dart';
import '../core/step_form_provider.dart';
import '../repositories/auth_repository.dart';

/// Parola sıfırlama: e-posta, kod ve yeni parola adımları (FR-05).
class PasswordResetProvider extends StepFormProvider {
  PasswordResetProvider(this._auth) : super(const {'email': 1, 'code': 2, 'password': 3});

  /// Cevap süre taşımaz; backend yeni kodu bu kadar saniyede bir gönderir.
  static const _resendAfterSeconds = 60;

  final AuthRepository _auth;

  /// Yeni kod istenebilmesine kalan süre.
  final countdown = Countdown();
  String _email = '';
  String _code = '';

  /// Kodun istendiği e-posta.
  String get email => _email;

  Future<bool> requestCode(String email) => send({'email': FieldRules.email(email)}, () async {
    _email = email.trim();
    await _auth.requestReset(_email);
    if (disposed) return;
    countdown.start(_resendAfterSeconds);
    openStep(2);
  });

  Future<bool> verify(String code) => send({'code': FieldRules.code(code)}, () async {
    await _auth.verifyReset(_email, code);
    if (disposed) return;
    _code = code;
    openStep(3);
  });

  Future<bool> confirm(String password) => send({
    'password': FieldRules.newPassword(password),
  }, () => _auth.confirmReset(_email, _code, password));

  @override
  void dispose() {
    countdown.dispose();
    super.dispose();
  }
}
