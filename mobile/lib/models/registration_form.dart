import 'session_user.dart';

/// Kayıt formunun değerleri.
///
/// Parola, kod doğrulanırken yeniden gönderilir; yalnız ekran açıkken bellekte durur.
class RegistrationForm {
  RegistrationForm({
    required this.role,
    required String fullName,
    required String email,
    required this.phone,
    required this.password,
  }) : fullName = fullName.trim(),
       email = email.trim();

  final UserRole role;
  final String fullName;
  final String email;

  /// "+90" ile başlar.
  final String phone;
  final String password;

  Map<String, String> toJson() => {
    'role': role.code,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'password': password,
  };
}
