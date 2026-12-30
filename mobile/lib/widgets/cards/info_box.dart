import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../text/linked_text.dart';
import '../text/text_link.dart';

/// Renkli zeminde bilgi; [link] yazının sonundaki bağlantıdır.
class InfoBox extends StatelessWidget {
  const InfoBox(this.text, {super.key, this.icon, this.link, this.textAlign});

  final String text;
  final IconData? icon;
  final TextLink? link;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: context.colors.infoBox,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        if (icon != null) Icon(icon, size: 18, color: context.colors.link),
        Expanded(
          child: LinkedText(
            text,
            link: link,
            style: const TextStyle(fontSize: 13.5),
            textAlign: textAlign,
          ),
        ),
      ],
    ),
  );
}
