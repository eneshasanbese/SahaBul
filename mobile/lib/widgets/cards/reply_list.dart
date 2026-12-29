import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'reply_tile.dart';

/// Solunda çizgi olan cevaplar, eskiden yeniye.
class ReplyList extends StatelessWidget {
  const ReplyList(this.replies, {super.key, required this.today});

  final List<ReplyData> replies;
  final DateTime today;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(left: 12),
    decoration: BoxDecoration(
      border: Border(left: BorderSide(width: 2, color: context.colors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [for (final reply in replies) ReplyTile(reply, today: today)],
    ),
  );
}
