import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// İki saat satırının arasında, sahanın kapalı olduğu süre.
class SlotGapNote extends StatelessWidget {
  const SlotGapNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, color: context.colors.textMuted),
    ),
  );
}
