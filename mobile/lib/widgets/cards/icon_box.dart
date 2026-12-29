import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Kayıt satırının solundaki simge kutusu.
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.colors.surfaceSecondary,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: 19, color: context.colors.link),
  );
}
