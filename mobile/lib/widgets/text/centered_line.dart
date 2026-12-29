import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'linked_text.dart';
import 'text_link.dart';

/// Ortalı soluk yazı; sonunda bağlantı olabilir.
class CenteredLine extends StatelessWidget {
  const CenteredLine({super.key, this.text, this.link});

  final String? text;
  final TextLink? link;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: LinkedText(
      text,
      link: link,
      style: TextStyle(color: context.colors.textMuted),
      textAlign: TextAlign.center,
    ),
  );
}
