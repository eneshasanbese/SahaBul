import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Kayıt satırının veya bildirimin solundaki simge kutusu.
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, required this.size, this.strong = false});

  final IconData icon;
  final double size;

  /// Kutu ana düğme renklerindedir.
  final bool strong;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: strong ? context.colors.primary : context.colors.surfaceSecondary,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: 19, color: strong ? context.colors.onPrimary : context.colors.link),
  );
}
