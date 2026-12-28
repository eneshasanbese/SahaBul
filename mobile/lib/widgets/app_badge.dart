import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Simgenin veya düğmenin köşesinde duran sayı.
class AppBadge extends StatelessWidget {
  const AppBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(color: context.colors.badge, borderRadius: BorderRadius.circular(8)),
    child: Text(
      '$count',
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: context.colors.onBadge),
    ),
  );
}
