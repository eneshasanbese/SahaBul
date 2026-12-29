import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';

/// Seçili filtre; etikete dokununca [onRemove] çalışır.
class FilterItem {
  const FilterItem(this.text, this.onRemove);

  final String text;
  final VoidCallback onRemove;
}

/// Seçili filtrelerin etiketleri.
class FilterChips extends StatelessWidget {
  const FilterChips(this.items, {super.key});

  final List<FilterItem> items;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 6, children: [for (final item in items) _chip(context, item)]);

  Widget _chip(BuildContext context, FilterItem item) {
    final colors = context.colors;
    return Semantics(
      button: true,
      hint: 'Filtreyi kaldır',
      child: Material(
        color: colors.infoBox,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: item.onRemove,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  Flexible(
                    child: Text(
                      item.text,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.link,
                      ),
                    ),
                  ),
                  Icon(LucideIcons.x, size: 14, color: colors.link),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
