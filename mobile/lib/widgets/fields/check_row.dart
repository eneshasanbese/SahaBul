import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import 'field_message.dart';

/// Onay kutusu ve yazısı; satırın her yerine dokunulur.
class CheckRow extends StatelessWidget {
  const CheckRow(this.text, this.value, this.onChanged, {super.key, this.error});

  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        checked: value,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              spacing: 10,
              children: [
                _square(context.colors),
                Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
              ],
            ),
          ),
        ),
      ),
      FieldMessage(error: error),
    ],
  );

  Widget _square(AppColors colors) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      color: value ? colors.primary : null,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(
        width: 2,
        color: error != null
            ? colors.danger
            : value
            ? colors.primary
            : colors.fieldBorder,
      ),
    ),
    child: value ? Icon(LucideIcons.check, size: 16, color: colors.onPrimary) : null,
  );
}
