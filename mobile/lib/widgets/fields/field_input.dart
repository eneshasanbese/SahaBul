import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Kutunun içindeki yazı alanı; kenarını ve başlığını kutusu çizer.
class FieldInput extends StatelessWidget {
  const FieldInput(
    this.controller, {
    super.key,
    this.hint,
    this.onChanged,
    this.keyboard,
    this.formatters,
    this.enabled = true,
    this.obscure = false,
    this.secret = false,
    this.lines = 1,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  });

  final TextEditingController controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final bool enabled;

  /// Parola gibi, yazılanı gizler.
  final bool obscure;

  /// Telefon değeri doldurmaz, kaydetmeyi önermez ve klavye öğrenmez.
  final bool secret;
  final int lines;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.bodyMedium!;
    final learns = !secret && !obscure;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboard,
      inputFormatters: formatters,
      enabled: enabled,
      obscureText: obscure,
      maxLines: lines,
      minLines: lines,
      autofillHints: secret ? null : const [],
      autocorrect: learns,
      enableSuggestions: learns,
      enableIMEPersonalizedLearning: learns,
      style: enabled ? style : style.copyWith(color: colors.hint),
      decoration: InputDecoration(
        isDense: true,
        border: InputBorder.none,
        contentPadding: padding,
        hintText: hint,
        hintStyle: style.copyWith(color: colors.hint),
      ),
    );
  }
}
