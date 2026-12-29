import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Ayrıntı ekranında içeriğin başlığı ve alt yazısı.
class DetailTitle extends StatelessWidget {
  const DetailTitle(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25)),
      Text(subtitle, style: TextStyle(fontSize: 13.5, color: context.colors.textMuted)),
    ],
  );
}
