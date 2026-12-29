import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'field_box.dart';
import 'field_input.dart';
import 'labeled_field.dart';

/// Tek satırlık yazı alanı.
///
/// Boş [error] yalnız kenarı hata renginde yapar; yazısı ortak alanlarda kullanılır.
class AppField extends StatelessWidget {
  const AppField(
    this.label,
    this.controller, {
    super.key,
    this.hint,
    this.helper,
    this.error,
    this.onChanged,
    this.keyboard,
    this.formatters,
    this.enabled = true,
    this.secret = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final bool enabled;

  /// Kart bilgisi: telefon doldurmaz, kaydetmeyi önermez ve klavye öğrenmez.
  final bool secret;

  @override
  Widget build(BuildContext context) => LabeledField(
    label,
    FieldBox(
      hasError: error != null,
      enabled: enabled,
      child: FieldInput(
        controller,
        hint: hint,
        onChanged: onChanged,
        keyboard: keyboard,
        formatters: formatters,
        enabled: enabled,
        secret: secret,
      ),
    ),
    helper: helper,
    error: error,
  );
}
