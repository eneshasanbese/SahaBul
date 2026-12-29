import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Başlığın altındaki sekmeler; sığmayanlar yana kayar.
class AppTabs extends StatelessWidget {
  const AppTabs(this.labels, this.selected, this.onSelect, {super.key});

  static const _height = 44.0;

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    child: Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      child: ContentWidth(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            spacing: 22,
            children: [
              for (final (index, label) in labels.indexed)
                _Tab(label, selected: index == selected, onTap: () => onSelect(index)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab(this.label, {required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            SizedBox(
              height: AppTabs._height,
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.link : colors.textMuted,
                  ),
                ),
              ),
            ),
            if (selected)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: colors.link,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
