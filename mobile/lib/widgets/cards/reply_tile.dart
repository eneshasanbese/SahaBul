import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'author_line.dart';
import 'flag_corner.dart';

/// Yoruma yazılan cevap; işletmenin cevabında [name] işletme adıdır.
class ReplyData {
  const ReplyData(this.name, this.date, this.text, {this.isBusiness = false, this.flag});

  final String name;
  final DateTime date;
  final String text;
  final bool isBusiness;

  /// 40 × 40 dokunma alanlı şikâyet bayrağı.
  final Widget? flag;
}

/// Tek cevap.
class ReplyTile extends StatelessWidget {
  const ReplyTile(this.reply, {super.key, required this.today});

  final ReplyData reply;
  final DateTime today;

  @override
  Widget build(BuildContext context) => FlagCorner(
    flag: reply.flag,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthorLine(
          reply.name,
          reply.date,
          today: today,
          fontSize: 13,
          hasFlag: reply.flag != null,
          isBusiness: reply.isBusiness,
        ),
        Text(reply.text, style: TextStyle(fontSize: 13.5, color: context.colors.textSecondary)),
      ],
    ),
  );
}
