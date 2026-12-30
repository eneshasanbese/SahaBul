import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';

enum UserRole {
  player('PLAYER', 'Oyuncu'),
  owner('OWNER', 'İşletme sahibi'),
  employee('EMPLOYEE', 'Çalışan'),
  admin('ADMIN', 'Sistem yöneticisi');

  const UserRole(this.code, this.label);

  /// Backend'deki adı (docs/06, Roller).
  final String code;

  /// Rol etiketinde yazan adı.
  final String label;

  static final _byCode = {for (final role in values) role.code: role};
}

/// Oturumu açık olan kişi; backend'in `AccountResponse` cevabı.
@immutable
class SessionUser {
  const SessionUser({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.businessApproved,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory SessionUser.fromJson(dynamic json) {
    if (json case {
      'fullName': final String fullName,
      'email': final String email,
      'phone': final String? phone,
      'role': final String code,
      'businessApproved': final bool businessApproved,
    }) {
      if (UserRole._byCode[code] case final role?) {
        return SessionUser(
          fullName: fullName,
          email: email,
          phone: phone,
          role: role,
          businessApproved: businessApproved,
        );
      }
    }
    throw const ServerError();
  }

  final String fullName;
  final String email;

  /// "+90" ile başlar; yöneticinin telefonu yoktur.
  final String? phone;
  final UserRole role;

  /// İşletmesi onaylandı mı; yalnız sahipte anlamlıdır.
  final bool businessApproved;

  /// İşletmesi yeni onaylanan sahip.
  SessionUser approved() => SessionUser(
    fullName: fullName,
    email: email,
    phone: phone,
    role: role,
    businessApproved: true,
  );

  (String, String, String?, UserRole, bool) get _fields =>
      (fullName, email, phone, role, businessApproved);

  @override
  bool operator ==(Object other) => other is SessionUser && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}
