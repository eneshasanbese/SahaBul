import 'dart:math';

import 'package:flutter/services.dart';

/// Kart alanına yalnız rakam yazdırır, ayracı kendisi koyar.
///
/// Ayraç, sonraki rakam yazılınca gelir; böylece silinirken takılmaz.
class DigitFormatter extends TextInputFormatter {
  const DigitFormatter._(this._length, {this._group = 0, this._separator = ''});

  /// "4111 1111 1111 1111"
  static const cardNumber = DigitFormatter._(16, group: 4, separator: ' ');

  /// "12/30"
  static const expiry = DigitFormatter._(4, group: 2, separator: '/');
  static const cvv = DigitFormatter._(3);

  final int _length;

  /// Kaç rakamda bir ayraç geldiği; 0 ise ayraç yoktur.
  final int _group;
  final String _separator;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = _digitsOf(newValue.text);
    // Dolu alanda araya yazılan rakam, sondakini silmesin.
    final wasFull = _digitsOf(oldValue.text).length == _length;
    if (digits.length > _length && wasFull && oldValue.selection.isCollapsed) return oldValue;

    final kept = digits.substring(0, min(digits.length, _length));
    final beforeCaret = _digitsOf(newValue.text.substring(0, max(0, newValue.selection.end)));
    final caret = min(beforeCaret.length, kept.length);
    return TextEditingValue(
      text: _grouped(kept),
      selection: TextSelection.collapsed(offset: _grouped(kept.substring(0, caret)).length),
    );
  }

  String _grouped(String digits) => [
    for (var index = 0; index < digits.length; index++) ...[
      if (_group > 0 && index > 0 && index % _group == 0) _separator,
      digits[index],
    ],
  ].join();

  static String _digitsOf(String text) => text.replaceAll(RegExp('[^0-9]'), '');
}

/// Kart alanlarının kontrolü; backend'dekiyle aynı kurallar (FR-33).
///
/// Hata yazısını, değer geçerliyse `null` döndürür.
abstract final class CardRules {
  static final _number = RegExp(r'^[0-9]{16}$');
  static final _expiry = RegExp(r'^(0[1-9]|1[0-2])/([0-9]{2})$');
  static final _cvv = RegExp(r'^[0-9]{3}$');

  static String? holder(String holder) =>
      holder.trim().isEmpty ? 'Kart üzerindeki ismi yaz.' : null;

  static String? number(String number) {
    final digits = number.replaceAll(' ', '');
    return _number.hasMatch(digits) && _passesLuhn(digits) ? null : 'Kart numarası geçersiz.';
  }

  /// İçinde bulunulan ay geçerlidir.
  static String? expiry(String expiry, DateTime today) {
    final match = _expiry.firstMatch(expiry);
    if (match == null) return 'Son kullanma tarihini AA/YY olarak yaz.';
    final (month, year) = (int.parse(match[1]!), 2000 + int.parse(match[2]!));
    final passed = year < today.year || (year == today.year && month < today.month);
    return passed ? 'Son kullanma tarihi geçmiş.' : null;
  }

  static String? cvv(String cvv) => _cvv.hasMatch(cvv) ? null : 'CVV 3 hane olmalı.';

  static bool _passesLuhn(String digits) {
    var sum = 0;
    for (var index = 0; index < digits.length; index++) {
      final digit = int.parse(digits[index]);
      // 16 hanede sondan ikinci ve onun gibi birer atlayan haneler ikiye katlanır.
      final value = index.isEven ? digit * 2 : digit;
      sum += value > 9 ? value - 9 : value;
    }
    return sum % 10 == 0;
  }
}
