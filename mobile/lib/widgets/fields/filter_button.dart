import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../app_badge.dart';

/// Filtre penceresini açan düğme; rozetinde seçili filtre sayısı yazar.
class FilterButton extends StatelessWidget {
  const FilterButton(this.onTap, this.count, {super.key});

  static const size = 44.0;

  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: 'Filtrele',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(width: 1.5, color: colors.fieldBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: size,
                child: Icon(LucideIcons.slidersHorizontal, color: colors.link),
              ),
            ),
          ),
          if (count > 0) Positioned(top: -7, right: -7, child: AppBadge(count)),
        ],
      ),
    );
  }
}
