import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../buttons/icon_link.dart';
import 'app_card.dart';
import 'author_line.dart';
import 'flag_corner.dart';
import 'reply_list.dart';
import 'reply_tile.dart';
import 'stars.dart';

/// Yorum ve cevapları. [onReply] verilirse altında "Cevap yaz" vardır.
class ReviewCard extends StatelessWidget {
  const ReviewCard(
    this.name,
    this.date,
    this.stars,
    this.text,
    this.replies, {
    super.key,
    required this.today,
    this.flag,
    this.onReply,
  });

  static const _vertical = 12.0;
  static const _gap = 10.0;

  final String name;
  final DateTime date;
  final int stars;
  final String text;
  final List<ReplyData> replies;
  final DateTime today;

  /// 40 × 40 dokunma alanlı şikâyet bayrağı.
  final Widget? flag;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.fromLTRB(
      AppCard.side,
      _vertical,
      AppCard.side,
      onReply == null ? _vertical : _vertical - IconLink.smallPadding,
    ),
    FlagCorner(
      flag: flag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthorLine(name, date, today: today, fontSize: 14, hasFlag: flag != null),
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerLeft, child: Stars(stars, 14)),
          const SizedBox(height: 6),
          Text(text),
          if (replies.isNotEmpty) ...[
            const SizedBox(height: _gap),
            ReplyList(replies, today: today),
          ],
          if (onReply != null) ...[
            const SizedBox(height: _gap - IconLink.smallPadding),
            Align(
              alignment: Alignment.centerLeft,
              child: IconLink.small(LucideIcons.reply, 'Cevap yaz', onReply!),
            ),
          ],
        ],
      ),
    ),
  );
}
