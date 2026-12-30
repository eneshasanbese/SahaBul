import '../core/errors/app_error.dart';
import '../core/field_rules.dart';
import '../core/step_form_provider.dart';
import '../models/invitation.dart';
import '../repositories/auth_repository.dart';
import '../repositories/invitation_repository.dart';
import 'session_provider.dart';

/// Formun yerine çizilen sonuç; davet kabul edilemedi.
sealed class InvitationResult {
  const InvitationResult();
}

class InvitationRefused extends InvitationResult {
  const InvitationRefused(this.refusal);

  final InvitationRefusal refusal;
}

/// Oyuncunun önce bitmesi gereken kayıtları var.
class InvitationBlocked extends InvitationResult {
  const InvitationBlocked(this.blockers);

  final List<InvitationBlocker> blockers;
}

/// Davetin kabulü (FR-67): girişsizde iki adım, oyuncuda yalnız kod.
class InvitationProvider extends StepFormProvider {
  InvitationProvider(this._invitations, this._auth, this._session)
    : super(const {'email': 1, 'code': 1, 'phone': 2, 'password': 2});

  final InvitationRepository _invitations;
  final AuthRepository _auth;
  final SessionProvider _session;
  String _email = '';
  String _code = '';
  bool _asksPhone = false;
  bool _mayBeAccepted = false;
  InvitationResult? _result;

  /// Doğrulanan e-posta ve kod.
  String get email => _email;
  String get code => _code;

  /// Hesabı olmayan kişiye telefonu da sorulur.
  bool get asksPhone => _asksPhone;

  InvitationResult? get result => _result;

  Future<bool> verify(String email, String code) =>
      send({'email': FieldRules.email(email), 'code': FieldRules.code(code)}, () async {
        _email = email.trim();
        _code = code;
        await _orResult(() async {
          final next = await _invitations.verify(_email, _code);
          if (disposed) return;
          if (next == InvitationStep.login) {
            _finish(const InvitationRefused(InvitationRefusal.loginRequired));
            return;
          }
          _asksPhone = next == InvitationStep.register;
          _mayBeAccepted = false;
          openStep(2);
        });
      });

  Future<bool> accept(String phone, String password) => send(
    {
      if (_asksPhone) 'phone': FieldRules.phone(phone),
      'password': FieldRules.newPassword(password),
    },
    () => _orResult(() async {
      final opened = await _accept(_asksPhone ? phone : null, password);
      await _session.open(opened.token, opened.user);
    }),
  );

  /// Kabulün cevabı yolda kaybolduysa kişi artık çalışandır; yeniden denerken, az önce
  /// belirlediği parolayla girişi açılır.
  Future<OpenedSession> _accept(String? phone, String password) async {
    try {
      return await _invitations.accept(_email, _code, phone, password);
    } on ApiError catch (error) {
      if (!_mayBeAccepted || !error.hasCode(InvitationRefusal.working.code)) rethrow;
      try {
        return await _auth.login(_email, password);
      } on ApiError {
        throw error;
      }
    } on AppError {
      _mayBeAccepted = true;
      rethrow;
    }
  }

  Future<bool> acceptAsPlayer(String code) => send(
    {'code': FieldRules.code(code)},
    () => _orResult(() async {
      final token = _session.token;
      await _invitations.acceptAsPlayer(code);
      // Backend oturumları kapattı; Giriş nedenini yazarak açılır.
      if (token != null) await _session.expire(token);
    }),
  );

  /// Kendi görünümü olan hatayı [result] yapar, diğerlerini forma bırakır.
  Future<void> _orResult(Future<void> Function() request) async {
    try {
      await request();
    } on ApiError catch (error) {
      if (error.hasCode('INVITATION_BLOCKED')) {
        _finish(InvitationBlocked(InvitationBlocker.listOf(error)));
      } else if (InvitationRefusal.of(error) case final refusal?) {
        _finish(InvitationRefused(refusal));
      } else {
        rethrow;
      }
    }
  }

  void _finish(InvitationResult result) {
    if (disposed) return;
    _result = result;
    notifyListeners();
  }
}
