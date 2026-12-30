import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Pencerede test kartının numarası ve vereceği sonuç.
class TestCardRow extends StatelessWidget {
  const TestCardRow(this.number, this.result, this.onTap, {super.key});

  final String number;
  final String result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(number, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(result, style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
            ],
          ),
        ),
      ),
    ),
  );
}
