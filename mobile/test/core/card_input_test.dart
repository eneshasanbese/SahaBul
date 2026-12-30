import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/card_input.dart';

/// İmlecin yeri `|` ile yazılır: "4111 |1".
TextEditingValue _value(String marked) => TextEditingValue(
  text: marked.replaceFirst('|', ''),
  selection: TextSelection.collapsed(offset: marked.indexOf('|')),
);

String _format(DigitFormatter formatter, String written, {String before = '|'}) {
  final result = formatter.formatEditUpdate(_value(before), _value(written));
  final caret = result.selection.baseOffset;
  return '${result.text.substring(0, caret)}|${result.text.substring(caret)}';
}

void main() {
  group('FR-33: DigitFormatter', () {
    test('ayraç, sonraki rakam yazılınca gelir', () {
      expect(_format(DigitFormatter.cardNumber, '4111|'), '4111|');
      expect(_format(DigitFormatter.cardNumber, '41111|'), '4111 1|');
      expect(_format(DigitFormatter.expiry, '12|'), '12|');
      expect(_format(DigitFormatter.expiry, '123|'), '12/3|');
      expect(_format(DigitFormatter.cvv, '123|'), '123|');
    });

    test('yapıştırılan yazının rakamları alınır, fazlası atılır', () {
      expect(_format(DigitFormatter.cardNumber, '4111-1111.1111 1111|'), '4111 1111 1111 1111|');
      expect(_format(DigitFormatter.cardNumber, '41111111111111119|'), '4111 1111 1111 1111|');
      expect(_format(DigitFormatter.expiry, '12/2030|'), '12/20|');
      expect(_format(DigitFormatter.cvv, '1a2b34|'), '123|');
      expect(_format(DigitFormatter.cvv, 'abc|'), '|');
    });

    test('ayracı silmek takılmaz: imleç soldaki rakamın yanına geçer', () {
      expect(_format(DigitFormatter.cardNumber, '4111|2', before: '4111 |2'), '4111| 2');
      expect(_format(DigitFormatter.cardNumber, '411|2', before: '4111| 2'), '411|2');
      expect(_format(DigitFormatter.cardNumber, '4111 |', before: '4111 2|'), '4111|');
    });

    test('ortaya yazınca imleç yazılan rakamın yanında kalır', () {
      expect(_format(DigitFormatter.cardNumber, '49|11 1', before: '4|11 1'), '49|11 1');
      expect(_format(DigitFormatter.cardNumber, '4111 9|1', before: '4111 |1'), '4111 9|1');
      expect(_format(DigitFormatter.cardNumber, '49|111 1', before: '4|111 1'), '49|11 11');
    });

    test('dolu alanda araya yazılan rakam sondakini silmez, seçilip yazılan değişir', () {
      const full = '4|111 1111 1111 1112';
      expect(_format(DigitFormatter.cardNumber, '49|111 1111 1111 1112', before: full), full);
      final replaced = DigitFormatter.cvv.formatEditUpdate(
        const TextEditingValue(
          text: '123',
          selection: TextSelection(baseOffset: 0, extentOffset: 3),
        ),
        _value('4567|'),
      );
      expect(replaced.text, '456');
    });
  });

  group('FR-33: CardRules', () {
    test('isim boş olamaz', () {
      expect(CardRules.holder('  '), 'Kart üzerindeki ismi yaz.');
      expect(CardRules.holder(' A '), isNull);
    });

    test('numara 16 hanedir ve Luhn\'a uyar', () {
      for (final number in const [
        '4111 1111 1111 1111',
        '4000 0000 0000 9995',
        '4000 0000 0000 0002',
      ]) {
        expect(CardRules.number(number), isNull, reason: number);
        final last = int.parse(number[18]);
        for (var other = 0; other < 10; other++) {
          if (other == last) continue;
          final wrong = number.replaceRange(18, 19, '$other');
          expect(CardRules.number(wrong), 'Kart numarası geçersiz.', reason: wrong);
        }
      }
      // İkisi de Luhn'a uyar ama 16 hane değildir.
      expect(CardRules.number('4222 2222 2222 2'), 'Kart numarası geçersiz.');
      expect(CardRules.number(''), 'Kart numarası geçersiz.');
    });

    test('son kullanma AA/YY biçimindedir; bu ay geçerli, geçen ay geçmiştir', () {
      const format = 'Son kullanma tarihini AA/YY olarak yaz.';
      const passed = 'Son kullanma tarihi geçmiş.';
      final today = DateTime.utc(2026, 12, 31);
      for (final (expiry, error) in const [
        ('12/26', null),
        ('01/27', null),
        ('11/26', passed),
        ('12/25', passed),
        ('13/30', format),
        ('00/30', format),
        ('12/3', format),
        ('', format),
      ]) {
        expect(CardRules.expiry(expiry, today), error, reason: expiry);
      }
    });

    test('CVV 3 hanedir', () {
      expect(CardRules.cvv('123'), isNull);
      expect(CardRules.cvv('12'), 'CVV 3 hane olmalı.');
    });
  });
}
