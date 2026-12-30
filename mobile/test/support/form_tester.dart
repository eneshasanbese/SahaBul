import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/fields/code_field.dart';
import 'package:sahabul/widgets/fields/field_box.dart';
import 'package:sahabul/widgets/fields/field_message.dart';
import 'package:sahabul/widgets/fields/labeled_field.dart';

/// Formu kişinin yaptığı gibi doldurur; alanı ekrandaki başlığıyla bulur.
extension FormTester on WidgetTester {
  Future<void> enter(String label, String text) => enterText(_inside(label, EditableText), text);

  Future<void> enterCode(String code) => enterText(
    find.descendant(of: find.byType(CodeField), matching: find.byType(EditableText)),
    code,
  );

  /// Alanda yazan değer.
  String textOf(String label) => widget<EditableText>(_inside(label, EditableText)).controller.text;

  String get code => widget<CodeField>(find.byType(CodeField)).controller.text;

  /// Alanın altındaki hata yazısı; yalnız kenarı hatalıysa boş metin.
  String? errorOf(String label) {
    final error = widget<FieldMessage>(_inside(label, FieldMessage)).error;
    expect(widget<FieldBox>(_inside(label, FieldBox)).hasError, error != null, reason: label);
    if (error != null && error.isNotEmpty) expect(find.text(error), findsWidgets, reason: label);
    return error;
  }

  String? get codeError => widget<CodeField>(find.byType(CodeField)).error;

  /// Ana düğmeye basar. Bekletilen cevapta düğmenin işareti hiç durmaz; o zaman
  /// [settle] `false` verilir.
  Future<void> submit(String label, {bool settle = true}) async {
    await tap(button(label));
    await (settle ? pumpAndSettle() : pump(const Duration(milliseconds: 10)));
  }

  bool isBusy(String label) => widget<PrimaryButton>(button(label)).busy;

  Finder button(String label) => find.byWidgetPredicate(
    (widget) => widget is PrimaryButton && widget.label == label,
    description: 'ana düğme "$label"',
  );

  /// Başlığı [label] olan alan.
  Finder fieldOf(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(LabeledField));

  Finder _inside(String label, Type type) =>
      find.descendant(of: fieldOf(label), matching: find.byType(type));
}

/// Ekranda görünen şeridin içindeki yazı.
Finder stripText(String text) =>
    find.descendant(of: find.byType(SnackBar), matching: find.text(text));
