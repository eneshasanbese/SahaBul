import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'flag_tap.dart';

/// Yorumun ve cevabın sağ üst köşesindeki şikâyet bayrağı.
class ComplaintFlag extends StatelessWidget {
  const ComplaintFlag({
    super.key,
    required this.complained,
    required this.label,
    required this.onTap,
  });

  static const _size = 16.0;

  /// Baş satırının üstünden simgeye boşluk; yazı büyüyünce simge satırın ortasında kalır.
  static double _topOf(BuildContext context) {
    const authorSize = 14.0;
    final height = DefaultTextStyle.of(context).style.height ?? 1;
    final line = MediaQuery.textScalerOf(context).scale(authorSize) * height;
    return ((line - _size) / 2).clamp(0, double.infinity);
  }

  final bool complained;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FlagTap(
    complained: complained,
    label: label,
    onTap: onTap,
    size: _size,
    color: context.colors.textMuted,
    alignment: Alignment.topRight,
    padding: EdgeInsets.only(top: _topOf(context)),
  );
}
