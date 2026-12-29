import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import 'icon_box.dart';

/// Penceredeki kayıt; [onTap] verilirse sağında ok vardır.
class RecordRow extends StatelessWidget {
  const RecordRow(this.icon, this.title, this.description, {super.key, this.onTap});

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: onTap != null,
      child: Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Row(
              spacing: 11,
              children: [
                IconBox(icon, size: 32),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(description, style: TextStyle(fontSize: 13, color: colors.textMuted)),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(LucideIcons.chevronRight, size: 16, color: colors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
