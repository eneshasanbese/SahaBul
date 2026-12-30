import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/ad_rules.dart';
import 'package:sahabul/models/ad.dart';

void main() {
  const noPosition = 'Mevki seç.';
  const noCount = 'Kaç kişi aradığını yaz.';
  const badCount = 'Kişi sayısı 1 ile 10 arasında olmalı.';
  const badFee = 'Geçerli bir ücret yaz.';

  test('FR-48: mevki seçilmelidir', () {
    expect(AdRules.position(null), noPosition);
    expect(AdRules.position(PlayerPosition.any), isNull);
  });

  test('FR-48: kişi sayısı 1–10 arasıdır; çok uzun sayı da hata verir', () {
    expect(AdRules.count(''), noCount);
    for (final text in ['0', '11', '9' * 23]) {
      expect(AdRules.count(text), badCount, reason: text);
    }
    for (final text in ['1', '10', '05']) {
      expect(AdRules.count(text), isNull, reason: text);
    }
  });

  test('FR-49: ücret boş olamaz, 0 olabilir', () {
    expect(AdRules.fee(''), 'Ücreti yaz. Ücretsizse 0 yaz.');
    for (final text in ['123456789', '10,555', '1.2.3']) {
      expect(AdRules.fee(text), badFee, reason: text);
    }
    for (final text in ['0', '0,00', '150', '12345678,50']) {
      expect(AdRules.fee(text), isNull, reason: text);
    }
  });

  test('çiftin altında iki alanın yazısı birleşir', () {
    expect(AdRules.pair(null, null), isNull);
    expect(AdRules.pair(noPosition, null), noPosition);
    expect(AdRules.pair(null, noCount), noCount);
    expect(AdRules.pair(null, badCount), badCount);
    expect(AdRules.pair(noPosition, noCount), 'Mevki seç ve kaç kişi aradığını yaz.');
    expect(AdRules.pair(noPosition, badCount), '$noPosition $badCount');
  });
}
