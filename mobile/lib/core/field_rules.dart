import 'dart:convert';

/// Hesap formlarındaki alanların kontrolü; backend'dekiyle aynı kurallar.
///
/// Hata yazısını, değer geçerliyse `null` döndürür.
abstract final class FieldRules {
  static const _maxName = 100;
  static const _maxEmail = 254;
  static const _minPassword = 8;

  /// BCrypt daha uzun parolayı işlemez (FR-03).
  static const _maxPasswordBytes = 72;
  static const _codeLength = 6;

  /// `ad@alan.uzantı`; alan adı noktayla ayrılmış en az iki parçadır.
  static final _email = RegExp(r'^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$');
  static final _phone = RegExp(r'^\+905[0-9]{9}$');
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp('[0-9]');

  static String? name(String name) => switch (name.trim().length) {
    0 => 'Adını yaz.',
    > _maxName => 'Ad en çok $_maxName karakter olabilir.',
    _ => null,
  };

  /// Telefon rezervasyonunda müşterinin adı.
  static String? customerName(String name) => switch (name.trim().length) {
    0 => 'Müşterinin adını yaz.',
    > _maxName => 'Müşterinin adı en çok $_maxName karakter olabilir.',
    _ => null,
  };

  static String? email(String email) {
    final trimmed = email.trim();
    final valid = trimmed.length <= _maxEmail && _email.hasMatch(trimmed);
    return valid ? null : 'Geçerli bir e-posta yaz.';
  }

  /// Aynı e-postanın karşılaştırılan yazılışı; büyük-küçük harf ve kenar boşluğu fark etmez.
  static String emailKey(String email) => email.trim().toLowerCase();

  /// [phone] "+90" ile başlar.
  static String? phone(String phone) =>
      _phone.hasMatch(phone) ? null : 'Cep telefonu 5 ile başlar ve 10 hanedir.';

  static String? newPassword(String password) {
    final strong =
        password.length >= _minPassword && _letter.hasMatch(password) && _digit.hasMatch(password);
    if (!strong) {
      return 'Parola en az $_minPassword karakter olmalı; bir harf ve bir rakam içermeli.';
    }
    return utf8.encode(password).length > _maxPasswordBytes ? 'Parola çok uzun.' : null;
  }

  static String? code(String code) =>
      code.length == _codeLength ? null : '$_codeLength haneli kodu yaz.';
}
