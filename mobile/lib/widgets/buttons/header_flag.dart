import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'flag_tap.dart';

/// İç başlığın sağındaki şikâyet bayrağı.
class HeaderFlag extends StatelessWidget {
  const HeaderFlag({super.key, required this.complained, required this.label, required this.onTap});

  final bool complained;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FlagTap(
    complained: complained,
    label: label,
    onTap: onTap,
    size: 22,
    color: context.colors.link,
    alignment: Alignment.centerRight,
  );
}
