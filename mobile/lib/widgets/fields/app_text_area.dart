import 'package:flutter/widgets.dart';

import '../../core/text_limit.dart';
import 'field_box.dart';
import 'field_input.dart';
import 'labeled_field.dart';

/// Dört satır görünen, sayaçlı yazı alanı. Sayaç ve sınır backend gibi sayar.
class AppTextArea extends StatelessWidget {
  const AppTextArea(
    this.label,
    this.controller,
    this.maxLength, {
    super.key,
    this.hint,
    this.helper,
    this.error,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final int maxLength;
  final String? hint;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (_, value, box) => LabeledField(
      label,
      box!,
      helper: helper,
      error: error,
      counter: '${value.text.length}/$maxLength',
    ),
    child: FieldBox(
      hasError: error != null,
      minHeight: 104,
      child: FieldInput(
        controller,
        hint: hint,
        onChanged: onChanged,
        keyboard: TextInputType.multiline,
        formatters: [TextLimit(maxLength)],
        lines: 4,
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 8),
      ),
    ),
  );
}
