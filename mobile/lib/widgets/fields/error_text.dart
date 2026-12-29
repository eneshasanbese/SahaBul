import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Alanın, seçimin veya penceredeki düğmenin yanındaki hata yazısı.
class ErrorText extends StatelessWidget {
  const ErrorText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.danger),
    ),
  );
}
