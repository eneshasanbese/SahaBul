import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Kenarlı, gölgesiz kart.
class AppCard extends StatelessWidget {
  const AppCard(
    this.child, {
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: side),
    this.onTap,
    this.color,
    this.borderColor,
  });

  /// Kartın içindeki yan boşluk.
  static const side = 14.0;
  static const _border = 1.0;

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  /// Verilmezse kartın olağan zemini ve kenarı.
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(width: _border, color: borderColor ?? context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding + const EdgeInsets.all(_border), child: child),
    ),
  );
}
