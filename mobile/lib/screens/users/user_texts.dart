import '../../models/session_user.dart';
import '../../models/user_summary.dart';

/// Askıya almanın ve yeniden açmanın, role göre değişen etkisi (docs/05 Ekran 23).
abstract final class UserTexts {
  static const _signedOut = 'Oturumu hemen kapanır ve giriş yapamaz.';
  static const _restored = 'Yeniden açınca hesap askıdan önceki durumuna döner.';

  /// Askıya alma onayının açıklaması.
  static String suspend(UserSummary user) => switch (user.role) {
    UserRole.player =>
      '$_signedOut Açık ilanı kapanır, cevaplanmamış istekleri düşer. Rezervasyonları ve kabul '
          'edildiği maçlar geçerli kalır.',
    UserRole.owner when user.businessApproved =>
      '$_signedOut Sahaları oyunculara görünmez, yeni rezervasyon alınmaz. Yapılmış '
          'rezervasyonlar geçerli kalır; çalışanları yalnız takvimi görür ve rezervasyon iptal '
          'eder.',
    _ => _signedOut,
  };

  /// Askıdaki hesabın bilgi kutusu.
  static String reactivate(UserSummary user) => switch (user.role) {
    UserRole.player => '$_restored Kapanan ilanı yeniden açılmaz.',
    UserRole.owner when user.businessApproved => '$_restored İşletmesi eski hâline döner.',
    _ => _restored,
  };
}
