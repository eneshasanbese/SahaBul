import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../cards/app_card.dart';
import '../cards/card_subtitle.dart';
import '../cards/card_title.dart';

/// Yöneticinin listesindeki işletme.
class BusinessCard extends StatelessWidget {
  const BusinessCard(
    this.name,
    this.place,
    this.detail, {
    super.key,
    this.tag,
    required this.onTap,
  });

  final String name;

  /// "Kadıköy, İstanbul".
  final String place;

  /// Sahibi ve sekmeye göre tarih veya saha sayısı.
  final String detail;
  final Widget? tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.textSecondary;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
      onTap: onTap,
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardTitle(name),
                CardSubtitle(place),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: color),
                ),
                if (tag case final tag?)
                  Padding(padding: const EdgeInsets.only(top: 5), child: tag),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 16, color: color),
        ],
      ),
    );
  }
}
