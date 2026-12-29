import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Küçük yükleniyor işareti; [onPrimary] ana düğmenin içindekidir.
class SmallSpinner extends StatelessWidget {
  const SmallSpinner({super.key, this.onPrimary = false});

  final bool onPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: onPrimary ? 20 : 24,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        strokeAlign: BorderSide.strokeAlignInside,
        color: onPrimary ? colors.onPrimary : colors.link,
        backgroundColor: onPrimary ? colors.onPrimary.withValues(alpha: 0.35) : colors.border,
        semanticsLabel: 'Yükleniyor',
      ),
    );
  }
}
