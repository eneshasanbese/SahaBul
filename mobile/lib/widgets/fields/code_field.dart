import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import 'field_message.dart';

/// E-postayla gelen 6 haneli kod.
///
/// Kutuların üstünde tek, görünmez bir yazı alanı durur; yapıştırma böyle çalışır.
class CodeField extends StatelessWidget {
  const CodeField(this.controller, {super.key, this.error, this.onChanged});

  static const _length = 6;

  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Stack(
        children: [
          ExcludeSemantics(
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, value, _) => Row(
                spacing: 7,
                children: [
                  for (var index = 0; index < _length; index++)
                    Expanded(child: _box(context, value.text, index)),
                ],
              ),
            ),
          ),
          Positioned.fill(child: _input()),
        ],
      ),
      FieldMessage(error: error, gap: 7),
    ],
  );

  Widget _box(BuildContext context, String code, int index) {
    final colors = context.colors;
    final isNext = error == null && index == code.length;
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: isNext ? 2 : 1.5,
          color: error != null
              ? colors.danger
              : isNext
              ? colors.link
              : colors.fieldBorder,
        ),
      ),
      child: Center(
        child: Text(
          index < code.length ? code[index] : '',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _input() => Opacity(
    opacity: 0,
    alwaysIncludeSemantics: true,
    child: Semantics(
      label: 'Kod',
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        // İmleç görünmediği için hep sonda durur.
        onTap: () => controller.selection = TextSelection.collapsed(offset: controller.text.length),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(_length),
        ],
        expands: true,
        maxLines: null,
        decoration: const InputDecoration(border: InputBorder.none),
      ),
    ),
  );
}
