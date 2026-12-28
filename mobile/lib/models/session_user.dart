enum UserRole {
  player('PLAYER'),
  owner('OWNER'),
  employee('EMPLOYEE'),
  admin('ADMIN');

  const UserRole(this.code);

  /// Backend'deki adı (docs/06, Roller).
  final String code;
}

/// Oturumu açık olan kişi.
class SessionUser {
  const SessionUser({required this.role, this.businessApproved = false});

  final UserRole role;

  /// İşletmesi onaylandı mı; yalnız sahipte anlamlıdır.
  final bool businessApproved;
}
