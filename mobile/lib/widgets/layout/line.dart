import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// 1 kalınlıkta ayırma çizgisi; [indent] iki yandaki boşluğudur.
class Line extends StatelessWidget {
  const Line({super.key, this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    margin: EdgeInsets.symmetric(horizontal: indent),
    color: context.colors.border,
  );
}
