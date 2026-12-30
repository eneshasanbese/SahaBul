import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/week_text.dart';
import '../../models/working_hours.dart';
import '../cards/app_card.dart';
import '../cards/status_tag.dart';

/// Bir günün çalışma saati; dokununca gün penceresi açılır.
class DayHoursRow extends StatelessWidget {
  const DayHoursRow(this.day, this.hours, this.onTap, {super.key, this.changed = false});

  /// Günün adı.
  final String day;

  /// Girilmediyse `null`; yerinde "Seç" yazar.
  final DayHours? hours;
  final VoidCallback onTap;

  /// Kaydedilmemiş değişiklik var.
  final bool changed;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    final open = hours != null && !hours!.isClosed;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 8),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(day, style: const TextStyle(fontWeight: FontWeight.w500)),
                      if (changed) const StatusTag('Değişti', StatusTone.positive),
                    ],
                  ),
                ),
                Text(
                  hours == null ? 'Seç' : WeekText.hours(hours!),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: open ? FontWeight.w600 : null,
                    color: open ? context.colors.text : muted,
                  ),
                ),
                Icon(LucideIcons.chevronRight, size: 16, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
