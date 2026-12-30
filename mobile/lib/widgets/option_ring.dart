import 'package:flutter/widgets.dart';

import '../core/theme/app_colors.dart';

/// Seçeneğin halkası; seçili olanınki dolgundur, seçilemeyeninki soluktur.
class OptionRing extends StatelessWidget {
  const OptionRing({super.key, required this.selected, this.enabled = true});

  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 21,
      height: 21,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          width: selected ? 6.5 : 2,
          color: switch ((enabled, selected)) {
            (false, _) => colors.border,
            (true, true) => colors.link,
            (true, false) => colors.textMuted,
          },
        ),
      ),
    );
  }
}
