import '../core/errors/app_error.dart';
import 'json_time.dart';

/// Kodu doğrulanan kişinin daveti nasıl kabul edeceği (FR-67).
enum InvitationStep {
  /// Hesabı yok: telefon ve parola yazar.
  register('REGISTER'),

  /// Hesabı pasif: yalnız yeni parola yazar.
  setPassword('SET_PASSWORD'),

  /// Oyuncu hesabı var: önce giriş yapar.
  login('LOGIN');

  const InvitationStep(this.code);

  /// Backend'deki adı.
  final String code;

  /// Beklenmeyen veride [ServerError] fırlatır.
  static InvitationStep fromJson(dynamic json) => switch (json) {
    {'nextStep': final String code} => values.firstWhere(
      (step) => step.code == code,
      orElse: () => throw const ServerError(),
    ),
    _ => throw const ServerError(),
  };
}

/// Kod doğruyken davetin neden kabul edilemediği; [code], backend'in hata kodudur.
enum InvitationRefusal {
  loginRequired('LOGIN_REQUIRED'),
  full('INVITATION_FULL'),
  owner('OWNER_CANNOT_JOIN'),
  admin('ADMIN_CANNOT_JOIN'),
  working('ALREADY_WORKING'),
  accountSuspended('ACCOUNT_SUSPENDED'),

  /// Davet eden işletmenin sahibi askıda.
  unavailable('INVITATION_UNAVAILABLE');

  const InvitationRefusal(this.code);

  final String code;

  /// Hata başka bir nedendense `null`.
  static InvitationRefusal? of(ApiError error) =>
      values.where((refusal) => error.hasCode(refusal.code)).firstOrNull;
}

/// Oyuncunun daveti kabul etmesini engelleyen kaydın türü.
enum BlockerType {
  hold('HOLD'),
  booking('BOOKING'),
  ad('AD'),
  joinRequest('JOIN_REQUEST'),
  participation('PARTICIPATION');

  const BlockerType(this.code);

  /// Backend'deki adı.
  final String code;

  static BlockerType fromCode(String code) =>
      values.firstWhere((type) => type.code == code, orElse: () => throw const ServerError());
}

/// Davet kabul edilmeden önce bitmesi gereken kayıt (FR-67).
class InvitationBlocker {
  const InvitationBlocker({
    required this.type,
    required this.businessName,
    required this.pitchName,
    required this.startsAt,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory InvitationBlocker.fromJson(dynamic json) => switch (json) {
    {
      'type': final String type,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'startsAt': final String startsAt,
    } =>
      InvitationBlocker(
        type: BlockerType.fromCode(type),
        businessName: businessName,
        pitchName: pitchName,
        startsAt: readTime(startsAt),
      ),
    _ => throw const ServerError(),
  };

  /// Hata cevabındaki `blockers` listesi, backend'in sırasıyla.
  static List<InvitationBlocker> listOf(ApiError error) => switch (error.body['blockers']) {
    final List<dynamic> blockers => [
      for (final blocker in blockers) InvitationBlocker.fromJson(blocker),
    ],
    _ => throw const ServerError(),
  };

  final BlockerType type;
  final String businessName;
  final String pitchName;
  final DateTime startsAt;
}
