import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/field_rules.dart';

const _nameEmpty = 'Adını yaz.';
const _nameLong = 'Ad en çok 100 karakter olabilir.';
const _emailInvalid = 'Geçerli bir e-posta yaz.';
const _phoneInvalid = 'Cep telefonu 5 ile başlar ve 10 hanedir.';
const _passwordWeak = 'Parola en az 8 karakter olmalı; bir harf ve bir rakam içermeli.';
const _passwordLong = 'Parola çok uzun.';
const _codeShort = '6 haneli kodu yaz.';

void main() {
  _check('FR-01: ad', FieldRules.name, {
    '': _nameEmpty,
    '   ': _nameEmpty,
    'Ayşe Nur İnce': null,
    'a' * 100: null,
    '  ${'a' * 100}  ': null,
    'a' * 101: _nameLong,
  });

  _check('FR-01: e-posta', FieldRules.email, {
    '': _emailInvalid,
    'oyuncu': _emailInvalid,
    'a@b': _emailInvalid,
    'a@b.': _emailInvalid,
    'a@.com': _emailInvalid,
    'a@b..com': _emailInvalid,
    'a@@b.com': _emailInvalid,
    'a b@example.com': _emailInvalid,
    'a@exam ple.com': _emailInvalid,
    'oyuncu@example.com': null,
    ' Oyuncu.Bir+saha@mail.example.com ': null,
    '${'a' * 242}@example.com': null,
    '${'a' * 243}@example.com': _emailInvalid,
  });

  _check('FR-01: telefon', FieldRules.phone, {
    '': _phoneInvalid,
    '+90': _phoneInvalid,
    '+90555000000': _phoneInvalid,
    '+904550000001': _phoneInvalid,
    '+905550000001': null,
  });

  _check('FR-03: yeni parola', FieldRules.newPassword, {
    '': _passwordWeak,
    'parola1': _passwordWeak,
    '12345678': _passwordWeak,
    'parolaparola': _passwordWeak,
    'şifre123': null,
    'ğüşıöçğ1': null,
    // Türkçeye özgü harf 2 bayttır: 71 + 1 ve 72 + 1 bayt.
    '${'a' * 71}1': null,
    '${'a' * 72}1': _passwordLong,
    '${'ş' * 35}a1': null,
    '${'ş' * 36}1': _passwordLong,
  });

  _check('FR-04: kod', FieldRules.code, {'': _codeShort, '12345': _codeShort, '012345': null});
}

/// Değer → beklenen hata yazısı; geçerli değerde `null`.
void _check(String name, String? Function(String) rule, Map<String, String?> expected) {
  test(name, () {
    for (final MapEntry(key: value, value: error) in expected.entries) {
      expect(rule(value), error, reason: '"$value"');
    }
  });
}
