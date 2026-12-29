import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';

/// Rezervasyonun ayı, günü ve gün adı.
class DateBox extends StatelessWidget {
  const DateBox(this.date, {super.key});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: context.colors.textMuted,
    );
    return Container(
      width: 50,
      constraints: const BoxConstraints(minHeight: 58),
      decoration: BoxDecoration(
        color: context.colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(Formats.shortMonth(date), style: small),
          Text('${date.day}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text(Formats.weekday(date), style: small),
        ],
      ),
    );
  }
}
