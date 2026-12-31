import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Bir günün bildirimlerinin üstündeki "Bugün", "Dün" veya tarih.
class DayHeader extends StatelessWidget {
  const DayHeader(this.text, {super.key, required this.first});

  final String text;

  /// Listenin ilk başlığı; diğerlerinin üstünde fazladan boşluk vardır.
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 3),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: context.colors.textMuted,
        ),
      ),
    ),
  );
}
