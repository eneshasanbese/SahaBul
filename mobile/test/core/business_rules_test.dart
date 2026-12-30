import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/business_rules.dart';

const _mobileInvalid = 'Cep telefonu 5 ile başlar ve 10 hanedir.';
const _landlineInvalid = 'Sabit hat 2, 3 veya 4 ile, 0850 numarası 850 ile başlar.';

const _istanbul = (id: 34, name: 'İstanbul');
const _kadikoy = (id: 444, name: 'Kadıköy');

void main() {
  _check('FR-11: işletme adı', BusinessRules.name, {
    '': 'İşletme adını yaz.',
    '   ': 'İşletme adını yaz.',
    'Merkez Halı Saha': null,
    'a' * 150: null,
    '  ${'a' * 150}  ': null,
    'a' * 151: 'İşletme adı en çok 150 karakter olabilir.',
  });

  _check('FR-11: cep telefonu', (phone) => BusinessRules.phone(phone, mobile: true), {
    '': _mobileInvalid,
    '+90555000000': _mobileInvalid,
    '+902160000000': _mobileInvalid,
    '+908500000000': _mobileInvalid,
    '+905550000001': null,
  });

  _check('FR-11: sabit hat ve 0850', (phone) => BusinessRules.phone(phone, mobile: false), {
    '': _landlineInvalid,
    '+90216000000': _landlineInvalid,
    '+9021600000000': _landlineInvalid,
    '+905550000001': _landlineInvalid,
    '+908510000000': _landlineInvalid,
    '+901160000000': _landlineInvalid,
    '+902160000000': null,
    '+903120000000': null,
    '+904420000000': null,
    '+908500000000': null,
  });

  test('FR-11: il ve ilçe', () {
    expect(BusinessRules.place(null, null), 'İl ve ilçe seç.');
    expect(BusinessRules.place(_istanbul, null), 'İlçe seç.');
    expect(BusinessRules.place(_istanbul, _kadikoy), isNull);
  });

  _check('FR-11: açık adres', BusinessRules.address, {
    '': 'Açık adresi yaz.',
    ' \n ': 'Açık adresi yaz.',
    'Örnek Mah. 1. Sok. No: 1': null,
  });

  _check('FR-11: vergi numarası', BusinessRules.taxNumber, {
    '': 'Vergi numarasını yaz.',
    '  ': 'Vergi numarasını yaz.',
    '12a4': 'Yalnız rakam yaz.',
    '12 34': 'Yalnız rakam yaz.',
    '-1234': 'Yalnız rakam yaz.',
    '1' * 30: null,
    ' 1234567890 ': null,
    '1' * 31: 'Vergi numarası en çok 30 hane olabilir.',
  });
}

/// [expected]: değer → hata yazısı, geçerliyse `null`.
void _check(String name, String? Function(String) rule, Map<String, String?> expected) =>
    test(name, () {
      for (final MapEntry(key: value, value: message) in expected.entries) {
        expect(rule(value), message, reason: '"$value"');
      }
    });
