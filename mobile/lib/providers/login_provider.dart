import '../core/errors/app_error.dart';
import '../core/field_rules.dart';
import '../core/form_provider.dart';
import '../core/routing/app_routes.dart';
import '../repositories/auth_repository.dart';
import 'pending_invitation.dart';
import 'session_provider.dart';

class LoginProvider extends FormProvider {
  LoginProvider(this._auth, this._session, this._invitation, {this.returnTo});

  /// Girişi engelleyen nedenler (docs/05, Ekran 1).
  static const _blockedTexts = {
    'INVALID_CREDENTIALS': 'E-posta veya parola yanlış.',
    'ACCOUNT_LOCKED': 'Çok fazla yanlış deneme yapıldı. 15 dakika sonra yeniden dene.',
    'ACCOUNT_UNVERIFIED': 'Kaydın tamamlanmadı. Aynı e-postayla yeniden kayıt ol.',
    'ACCOUNT_PASSIVE':
        'Hesabın kapalı. Aynı e-postayla yeniden kayıt ol veya yeni bir davet kabul et.',
    'ACCOUNT_SUSPENDED': 'Hesabın askıya alındı.',
  };

  /// Yazısı parolanın altında duran ortak hatada e-postanın hatası.
  static const _sharedError = '';

  final AuthRepository _auth;
  final SessionProvider _session;
  final PendingInvitation _invitation;
  final String? returnTo;

  Future<bool> submit(String email, String password) => send(
    {'email': FieldRules.email(email), 'password': password.isEmpty ? 'Parolanı yaz.' : null},
    () async {
      final opened = await _auth.login(email.trim(), password);
      if (disposed) return;
      final invited = _invitation.belongsTo(email);
      if (!invited) _invitation.clear();
      await _session.open(
        opened.token,
        opened.user,
        returnTo: invited ? AppRoutes.invitation : returnTo,
      );
    },
  );

  /// Alanın değeri değişti. Ortak hata iki alandan birden kalkar.
  void fieldChanged(String field) =>
      errors.of('email') == _sharedError ? errors.replaceAll(const {}) : errors.clear(field);

  @override
  Map<String, String> fieldErrorsOf(ApiError error) => switch (_blockedTexts[error.code]) {
    final text? => {'email': _sharedError, 'password': text},
    null => super.fieldErrorsOf(error),
  };
}
