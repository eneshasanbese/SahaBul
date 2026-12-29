import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import 'field_box.dart';
import 'field_input.dart';
import 'labeled_field.dart';

/// Telefon numarası; değeri `controller.phone` ile okunur ve yazılır.
class PhoneField extends StatelessWidget {
  const PhoneField(
    this.controller, {
    super.key,
    this.label = 'Telefon',
    this.hint = '5XX XXX XX XX',
    this.prefix = true,
    this.error,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hint;

  /// Kutunun solundaki "+90" ve çizgisi.
  final bool prefix;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final input = FieldInput(
      controller,
      hint: hint,
      onChanged: onChanged,
      keyboard: TextInputType.phone,
      formatters: [PhoneFormatter()],
      padding: EdgeInsets.fromLTRB(prefix ? 0 : 12, 12, 12, 12),
    );
    return LabeledField(
      label,
      FieldBox(
        hasError: error != null,
        child: !prefix
            ? input
            : Row(
                children: [
                  const SizedBox(width: 12),
                  const Text('+90', style: TextStyle(fontWeight: FontWeight.w600)),
                  Container(
                    width: 1.5,
                    height: 20,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: context.colors.border,
                  ),
                  Expanded(child: input),
                ],
              ),
      ),
      error: error,
    );
  }
}

extension PhoneController on TextEditingController {
  /// "+90" ve yazılan haneler; alan boşsa boş metin.
  String get phone => text.isEmpty ? '' : '+90${_digitsOf(text)}';

  set phone(String phone) => text = Formats.phoneGroups(phone.replaceFirst('+90', ''));
}

/// Rakamları yazılırken 3-3-2-2 gruplar; başa yazılan 0, 90 ve +90'ı atar.
class PhoneFormatter extends TextInputFormatter {
  static const _length = 10;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final written = _digitsOf(newValue.text);
    final digits = _withoutPrefix(written);
    // Dolu alanda araya yazılan rakam, sondakini silmesin.
    final wasFull = _digitsOf(oldValue.text).length == _length;
    if (digits.length > _length && wasFull && oldValue.selection.isCollapsed) return oldValue;

    final kept = digits.substring(0, min(digits.length, _length));
    final beforeCaret = _digitsOf(newValue.text.substring(0, max(0, newValue.selection.end)))
        .length;
    final removed = written.length - digits.length;
    final caret = (beforeCaret - removed).clamp(0, kept.length);
    return TextEditingValue(
      text: Formats.phoneGroups(kept),
      selection: TextSelection.collapsed(
        offset: Formats.phoneGroups(kept.substring(0, caret)).length,
      ),
    );
  }

  static String _withoutPrefix(String digits) {
    final hasCountryCode = digits.length > _length && digits.startsWith('90');
    final national = hasCountryCode ? digits.substring(2) : digits;
    return national.startsWith('0') ? national.substring(1) : national;
  }
}

String _digitsOf(String text) => text.replaceAll(RegExp(r'\D'), '');
