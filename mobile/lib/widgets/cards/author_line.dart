import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import 'role_tag.dart';

/// Yorumun ve cevabın baş satırı: yazan, tarih ve bayrağa bırakılan yer.
class AuthorLine extends StatelessWidget {
  const AuthorLine(
    this.name,
    this.date, {
    super.key,
    required this.today,
    required this.fontSize,
    required this.hasFlag,
    this.isBusiness = false,
  });

  static const _flagIconSize = 16.0;

  final String name;
  final DateTime date;
  final DateTime today;
  final double fontSize;
  final bool hasFlag;
  final bool isBusiness;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(right: hasFlag ? _flagIconSize : 0),
    child: Row(
      children: [
        Flexible(
          child: Text(
            name,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
          ),
        ),
        if (isBusiness) ...[const SizedBox(width: 6), const RoleTag('İşletme', small: true)],
        const SizedBox(width: 7),
        Text(
          Formats.date(date, today: today),
          style: TextStyle(fontSize: 12, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}
