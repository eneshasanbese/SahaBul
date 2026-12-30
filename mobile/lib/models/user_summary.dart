import '../core/errors/app_error.dart';
import 'json_time.dart';
import 'session_user.dart';

/// Hesabın durumu; askı bundan ayrı tutulur (docs/06, Hesap durumları).
enum AccountStatus {
  unverified('UNVERIFIED'),
  active('ACTIVE'),
  passive('PASSIVE');

  const AccountStatus(this.code);

  /// Backend'deki adı.
  final String code;

  static AccountStatus fromCode(String code) =>
      values.firstWhere((status) => status.code == code, orElse: () => throw const ServerError());
}

/// Yöneticinin listesindeki kullanıcı; backend'in `UserSummaryResponse` cevabı.
class UserSummary {
  const UserSummary({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.status,
    required this.suspendedAt,
    required this.businessApproved,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory UserSummary.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'fullName': final String fullName,
      'email': final String email,
      'role': final String role,
      'status': final String status,
      'suspendedAt': final String? suspendedAt,
      'businessApproved': final bool businessApproved,
    }) {
      return UserSummary(
        id: id,
        fullName: fullName,
        email: email,
        role: UserRole.fromCode(role),
        status: AccountStatus.fromCode(status),
        suspendedAt: suspendedAt == null ? null : readTime(suspendedAt),
        businessApproved: businessApproved,
      );
    }
    throw const ServerError();
  }

  final int id;
  final String fullName;
  final String email;
  final UserRole role;

  /// Askıdayken de değişmez.
  final AccountStatus status;

  /// Askıda değilse `null`.
  final DateTime? suspendedAt;

  /// Onaylı işletmesi olan sahip mi.
  final bool businessApproved;

  bool get suspended => suspendedAt != null;
}
