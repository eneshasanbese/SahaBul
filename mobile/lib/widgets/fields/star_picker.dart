import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../filled_icon.dart';
import 'error_text.dart';
import 'field_label.dart';

/// 1–5 puan seçilen yıldızlar; [value] `null` ise hiçbiri seçili değildir.
class StarPicker extends StatelessWidget {
  const StarPicker(this.label, this.value, this.onSelect, {super.key, this.error});

  static const _count = 5;
  static const _starSize = 34.0;
  static const _touchSize = 44.0;

  final String label;
  final int? value;
  final ValueChanged<int> onSelect;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FieldLabel(label),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [for (var star = 1; star <= _count; star++) _star(context, star)],
      ),
      if (error case final error?)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Center(child: ErrorText(error)),
        ),
    ],
  );

  Widget _star(BuildContext context, int star) => Semantics(
    button: true,
    selected: star == value,
    label: '$star puan',
    child: InkResponse(
      onTap: () => onSelect(star),
      radius: _touchSize / 2,
      child: SizedBox.square(
        dimension: _touchSize,
        child: Center(
          child: FilledIcon(
            FilledIconType.star,
            size: _starSize,
            color: star <= (value ?? 0) ? context.colors.ratingStar : context.colors.fieldBorder,
          ),
        ),
      ),
    ),
  );
}
