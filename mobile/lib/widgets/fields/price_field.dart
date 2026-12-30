import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app_field.dart';

/// Tutar yazılan alan; yazılanı `PriceInput` okur.
class PriceField extends StatelessWidget {
  const PriceField(
    this.label,
    this.controller, {
    super.key,
    this.helper,
    this.error,
    this.onChanged,
  });

  static final _allowed = FilteringTextInputFormatter.allow(RegExp('[0-9.,]'));

  final String label;
  final TextEditingController controller;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => AppField(
    label,
    controller,
    hint: 'TL',
    helper: helper,
    error: error,
    onChanged: onChanged,
    keyboard: const TextInputType.numberWithOptions(decimal: true),
    formatters: [_allowed],
  );
}
