import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Başka bir yazının kısa alıntısı; en çok 2 satırdır.
class QuoteBox extends StatelessWidget {
  const QuoteBox(this.name, this.text, {super.key});

  final String name;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: context.colors.surfaceSecondary,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: name,
            style: TextStyle(fontWeight: FontWeight.w600, color: context.colors.text),
          ),
          const WidgetSpan(child: SizedBox(width: 4)),
          TextSpan(text: text),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
    ),
  );
}
