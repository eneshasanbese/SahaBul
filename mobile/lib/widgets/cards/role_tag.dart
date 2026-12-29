import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'tag_box.dart';

/// Kişinin rolü; [small] yorum cevabındaki "İşletme" etiketidir.
class RoleTag extends StatelessWidget {
  const RoleTag(this.text, {super.key, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) =>
      TagBox(text, background: context.colors.infoBox, color: context.colors.link, small: small);
}
