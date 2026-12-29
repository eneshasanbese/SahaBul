import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../layout/part_spacing.dart';

/// Sayfadaki bölümün başlığı; [trailing] sağdaki soluk yazıdır.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: PartSpacing.aboveSectionOf(context)),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
      ],
    ),
  );
}
