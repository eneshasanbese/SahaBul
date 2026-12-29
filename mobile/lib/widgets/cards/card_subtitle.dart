import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Kart adının altındaki soluk yazı; tek satırda kalır.
class CardSubtitle extends StatelessWidget {
  const CardSubtitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(fontSize: 13, color: context.colors.textMuted),
  );
}
