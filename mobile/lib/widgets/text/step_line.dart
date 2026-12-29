import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Adımlı formun ilerlemesi; [done], süren adımı da sayar.
class StepLine extends StatelessWidget {
  const StepLine(this.total, this.done, {super.key});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) => ContentWidth(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        spacing: 6,
        children: [
          for (var step = 1; step <= total; step++)
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: step <= done ? context.colors.primary : context.colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
