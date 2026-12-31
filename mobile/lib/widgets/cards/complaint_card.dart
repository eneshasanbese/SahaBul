import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/complaint.dart';
import 'app_card.dart';
import 'complaint_tag.dart';
import 'quote_box.dart';
import 'status_tag.dart';

/// Yöneticinin listesindeki şikâyet. Sonuçlanan şikâyette sonucun tarihi ve etiketi vardır.
class ComplaintCard extends StatelessWidget {
  const ComplaintCard(this.complaint, {super.key, required this.today, required this.onTap});

  final ComplaintSummary complaint;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final outcome = complaint.outcome;
    final date = Formats.turkey(outcome?.at ?? complaint.createdAt);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
      onTap: onTap,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _ends(
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                StatusTag(complaint.type.label, StatusTone.neutral),
                Flexible(
                  child: Text(
                    complaint.reason.label,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            Text(
              Formats.date(date, today: today),
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          ),
          QuoteBox(complaint.authorName, complaint.text ?? _match),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _ends(
                  Text(
                    'Şikâyet eden: ${complaint.reporterName}',
                    style: TextStyle(fontSize: 13, color: colors.textMuted),
                  ),
                  outcome == null ? null : complaintTag(outcome.result),
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 16, color: colors.textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  /// Satırın iki ucu; [end] yanına sığmazsa alt satıra geçer.
  static Widget _ends(Widget start, Widget? end) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    runSpacing: 4,
    children: [start, ?end],
  );

  /// Notsuz ilanın metni: "Rıhtım Spor Tesisi, Cmt 26 Ara, 22:00".
  String get _match => [
    complaint.businessName,
    if (complaint.startsAt case final startsAt?) Formats.shortDateTime(Formats.turkey(startsAt)),
  ].join(', ');
}
