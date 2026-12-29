import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/turkish_text.dart';

void main() {
  test('FR-22: arama metni backend ile aynı kuralla hazırlanır', () {
    expect(TurkishText.searchKey('  IŞIK İnönü '), 'ışık inönü');
    expect(TurkishText.searchKey('   '), '');
  });

  test('küçük ve büyük harf I/ı ile İ/i ayrımını korur', () {
    expect(TurkishText.lower('ISPARTA İZMİR'), 'ısparta izmir');
    expect(TurkishText.upper('ısparta izmir'), 'ISPARTA İZMİR');
  });

  test('baş harfler', () {
    expect(TurkishText.initials('ışıl inan'), 'Iİ');
    expect(TurkishText.initials('Ayşe Nur İnce'), 'Aİ');
    expect(TurkishText.initials('admin'), 'A');
    expect(TurkishText.initials('  Can   Su '), 'CS');
    expect(TurkishText.initials(''), '');
  });

  test('iyelik eki', () {
    expect(
      [
        for (final name in [
          'Selin Ak',
          'Ahmet Demir',
          'Can Su',
          'Cem Koç',
          'Ece Kaya',
          'Ali Örgü',
          'IŞIK',
          'Mehmet Ş.',
          'Naim Kâ',
          'Ş.',
        ])
          TurkishText.possessive(name),
      ],
      [
        "Selin Ak'ın",
        "Ahmet Demir'in",
        "Can Su'nun",
        "Cem Koç'un",
        "Ece Kaya'nın",
        "Ali Örgü'nün",
        "IŞIK'ın",
        "Mehmet Ş.'in",
        "Naim Kâ'nın",
        "Ş.'in",
      ],
    );
  });
}
