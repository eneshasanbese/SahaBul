import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/text_limit.dart';

void main() {
  final limit = TextLimit(500);

  TextEditingValue at(String text, int caret) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: caret),
  );

  test('500 sınırına 300 emoji yapıştırınca 250 emoji kalır', () {
    final result = limit.formatEditUpdate(TextEditingValue.empty, at('😀' * 300, 600));
    expect(result.text, '😀' * 250);
    expect(result.selection.end, 500);
  });

  test('499 harften sonraki emoji bölünmeden atılır', () {
    final old = at('a' * 499, 499);
    expect(limit.formatEditUpdate(old, at('${'a' * 499}😀', 501)).text, 'a' * 499);
  });

  test('dolu alanda araya harf yazılmaz, sondaki yazı kaybolmaz', () {
    final full = at('${'a' * 499}z', 3);
    expect(limit.formatEditUpdate(full, at('aaaX${'a' * 496}z', 4)), full);
  });

  test('dolu alanda silme ve seçili yazının yerine yazma çalışır', () {
    final full = at('a' * 500, 500);
    expect(limit.formatEditUpdate(full, at('a' * 499, 499)).text, 'a' * 499);

    final selected = TextEditingValue(
      text: 'a' * 500,
      selection: const TextSelection(baseOffset: 0, extentOffset: 10),
    );
    expect(limit.formatEditUpdate(selected, at('b${'a' * 490}', 1)).text, 'b${'a' * 490}');
  });
}
