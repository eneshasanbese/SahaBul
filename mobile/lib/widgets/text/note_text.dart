import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

class NoteText extends StatelessWidget {
  const NoteText(this.text, {super.key, this.textAlign});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: TextStyle(fontSize: 13, color: context.colors.textMuted),
  );
}
