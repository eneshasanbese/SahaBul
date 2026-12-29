import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import 'field_box.dart';
import 'field_input.dart';
import 'filter_button.dart';

/// Ad araması; [onFilter] verilirse sağında filtre düğmesi vardır.
class SearchField extends StatelessWidget {
  const SearchField(this.controller, this.hint, {super.key, this.onFilter, this.filterCount = 0});

  final TextEditingController controller;
  final String hint;
  final VoidCallback? onFilter;
  final int filterCount;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: FieldBox(
          minHeight: 44,
          radius: 12,
          background: context.colors.surface,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(LucideIcons.search, size: 18, color: context.colors.textMuted),
              const SizedBox(width: 9),
              Expanded(
                child: FieldInput(
                  controller,
                  hint: hint,
                  padding: const EdgeInsets.fromLTRB(0, 10, 12, 10),
                ),
              ),
            ],
          ),
        ),
      ),
      if (onFilter != null) FilterButton(onFilter!, filterCount),
    ],
  );
}
