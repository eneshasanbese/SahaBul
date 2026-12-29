import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

class NoteText extends StatelessWidget {
  const NoteText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 13, color: context.colors.textMuted));
}
