import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../buttons/icon_tap.dart';
import 'field_box.dart';
import 'field_input.dart';
import 'labeled_field.dart';

/// Değeri gizli gelen alan; sağdaki simge gösterir ve gizler.
class PasswordField extends StatefulWidget {
  const PasswordField(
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
  final bool secret;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  void _toggle() => setState(() => _visible = !_visible);

  @override
  Widget build(BuildContext context) => LabeledField(
    widget.label,
    FieldBox(
      hasError: widget.error != null,
      enabled: widget.enabled,
      child: Row(
        children: [
          Expanded(
            child: FieldInput(
              widget.controller,
              hint: widget.hint,
              onChanged: widget.onChanged,
              keyboard: widget.keyboard,
              formatters: widget.formatters,
              enabled: widget.enabled,
              secret: widget.secret,
              obscure: !_visible,
            ),
          ),
          IconTap(
            _visible ? LucideIcons.eyeOff : LucideIcons.eye,
            _visible ? 'Gizle' : 'Göster',
            widget.enabled ? _toggle : null,
            size: 18,
            // Simgenin sağında 12 boşluk kalır.
            area: 42,
            color: widget.enabled ? context.colors.textMuted : context.colors.hint,
          ),
        ],
      ),
    ),
    helper: widget.helper,
    error: widget.error,
  );
}
