import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Mevki ve seviye: "Forvet · İyi". Yeri kalmayan satırda [faded] verilir.
class PositionText extends StatelessWidget {
  const PositionText(this.position, this.level, {super.key, this.before = '', this.faded = false});

  final String position;
  final String level;

  /// Mevkiden önce gelen soluk yazı.
  final String before;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final soft = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: faded ? colors.hint : colors.textMuted,
    );
    return Text.rich(
      TextSpan(
        children: [
          if (before.isNotEmpty) TextSpan(text: '$before ', style: soft),
          TextSpan(text: position),
          TextSpan(text: ' · $level', style: soft),
        ],
      ),
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: faded ? colors.hint : colors.text,
      ),
    );
  }
}
