import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Metin alanının karakter sınırı.
///
/// Backend gibi `String.length` ile sayar; `TextField.maxLength` emojiyi 1 sayıp
/// backend'in reddedeceği yazıya izin verir.
class TextLimit extends TextInputFormatter {
  TextLimit(this.maxLength);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.length <= maxLength) return newValue;
    // Dolu alanda araya yazılan harf, sondaki yazıyı silmesin.
    final wasFull = oldValue.text.length >= maxLength;
    if (wasFull && oldValue.selection.isCollapsed) return oldValue;

    final text = _cut(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: min(newValue.selection.end, text.length)),
    );
  }

  /// Emojiyi ortadan bölmeden keser.
  String _cut(String text) {
    final kept = StringBuffer();
    for (final character in text.characters) {
      if (kept.length + character.length > maxLength) break;
      kept.write(character);
    }
    return kept.toString();
  }
}
