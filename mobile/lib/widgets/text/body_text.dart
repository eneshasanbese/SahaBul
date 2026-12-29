import 'package:flutter/widgets.dart';

import 'bold_spans.dart';

/// Açıklama; vurgulanan kısım `**` arasında yazılır.
class BodyText extends StatelessWidget {
  const BodyText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(children: boldSpans(text)), style: const TextStyle(fontSize: 14.5));
}
