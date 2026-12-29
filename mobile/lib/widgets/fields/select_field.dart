import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import 'field_box.dart';
import 'labeled_field.dart';

/// Seçim penceresini açan alan. [value] seçilmemişse, [onTap] pasifken `null`'dır.
class SelectField extends StatelessWidget {
  const SelectField(this.label, this.value, this.onTap, {super.key, this.helper, this.error});

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    return LabeledField(
      label,
      Semantics(
        button: true,
        enabled: enabled,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: FieldBox(
            hasError: error != null,
            enabled: enabled,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      value ?? 'Seç',
                      style: TextStyle(color: enabled && value != null ? colors.text : colors.hint),
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 18,
                    color: enabled ? colors.textMuted : colors.hint,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      helper: helper,
      error: error,
    );
  }
}
