import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'bold_spans.dart';
import 'text_link.dart';

/// Sonunda bağlantı olabilen yazı; bağlantı yazıyla birlikte alt satıra geçer.
class LinkedText extends StatefulWidget {
  const LinkedText(this.text, {super.key, this.link, this.style, this.textAlign});

  final String? text;
  final TextLink? link;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  late final _tap = TapGestureRecognizer()..onTap = () => widget.link?.onTap();

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LinkedText(:text, :link) = widget;
    return Text.rich(
      TextSpan(
        children: [
          if (text != null) ...boldSpans(text),
          if (text != null && link != null) const TextSpan(text: ' '),
          if (link != null)
            TextSpan(
              text: link.text,
              recognizer: _tap,
              style: TextStyle(fontWeight: FontWeight.w600, color: context.colors.link),
            ),
        ],
      ),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}
