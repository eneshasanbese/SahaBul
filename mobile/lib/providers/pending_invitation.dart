import '../core/field_rules.dart';

/// Daveti kabul etmek için girişe giden kişinin e-postası ve kodu (FR-67).
///
/// Kod yalnız burada, bellekte durur; adrese, kayda ve güvenli depoya yazılmaz.
class PendingInvitation {
  String? _email;
  String? _code;

  String? get email => _email;

  void keep(String email, String code) {
    _email = email.trim();
    _code = code;
  }

  bool belongsTo(String email) => switch (_email) {
    final invited? => FieldRules.emailKey(invited) == FieldRules.emailKey(email),
    null => false,
  };

  /// Davet [email]'inse kodu verir. Kod, başkasının da olsa, bir kez okunur.
  String? take(String email) {
    final code = belongsTo(email) ? _code : null;
    clear();
    return code;
  }

  void clear() {
    _email = null;
    _code = null;
  }
}
