import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'tag_box.dart';

enum StatusTone { positive, neutral, negative }

/// Kaydın durumu; anlamı rengiyle de belli olur.
class StatusTag extends StatelessWidget {
  const StatusTag(this.text, this.tone, {super.key});

  final String text;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, color) = switch (tone) {
      StatusTone.positive => (colors.infoBox, colors.link),
      StatusTone.neutral => (colors.surfaceSecondary, colors.textSecondary),
      StatusTone.negative => (colors.surfaceSecondary, colors.danger),
    };
    return TagBox(text, background: background, color: color);
  }
}
