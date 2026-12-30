import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../cards/app_card.dart';

/// Açılıp kapanan ayar; satırın her yerine dokunulur.
class SwitchRow extends StatelessWidget {
  const SwitchRow(this.text, this.value, this.onChanged, {super.key, this.icon});

  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: InkWell(
      onTap: () => onChanged(!value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 8),
          child: Row(
            spacing: 11,
            children: [
              if (icon != null) Icon(icon, color: context.colors.textSecondary),
              Expanded(
                child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
              _switch(context.colors),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _switch(AppColors colors) => Container(
    width: 46,
    height: 28,
    padding: const EdgeInsets.all(3),
    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
    decoration: BoxDecoration(
      color: value ? colors.primary : colors.fieldBorder,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: value ? colors.onPrimary : colors.surface,
        shape: BoxShape.circle,
      ),
    ),
  );
}
