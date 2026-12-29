import 'package:flutter/widgets.dart';

/// `**` arasındaki kısmı 600 kalınlıkta yazar: "**Gerekçe:** adres eksik".
List<InlineSpan> boldSpans(String text) => [
  for (final (index, part) in text.split('**').indexed)
    if (part.isNotEmpty)
      TextSpan(
        text: part,
        style: index.isOdd ? const TextStyle(fontWeight: FontWeight.w600) : null,
      ),
];
