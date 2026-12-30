import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Düz yazı: kullanıcının yazdığı uzun metin.
class PlainText extends StatelessWidget {
  const PlainText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: context.colors.textSecondary));
}
