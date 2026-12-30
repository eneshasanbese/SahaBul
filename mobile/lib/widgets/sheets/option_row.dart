import 'package:flutter/material.dart';

import '../option_ring.dart';

/// Penceredeki seçenek; seçili olanın halkası dolgundur.
class OptionRow extends StatelessWidget {
  const OptionRow(this.text, this.selected, this.onTap, {super.key});

  static const height = 50.0;

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: height),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              OptionRing(selected: selected),
              Expanded(
                child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
