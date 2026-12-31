import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_notification.dart';
import '../cards/app_card.dart';
import '../cards/icon_box.dart';

/// Okunmuş veya okunmamış bildirim. Saat Türkiye saatidir; günü `DayHeader` yazar.
class NotificationCard extends StatelessWidget {
  const NotificationCard(this.notification, {super.key, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final unread = !notification.read;
    return Semantics(
      // Yoksa ekran okuyucu üstteki gün başlığını kartla birlikte okur.
      container: true,
      label: unread ? 'Okunmamış' : null,
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        onTap: onTap,
        color: unread ? colors.unreadBackground : null,
        borderColor: unread ? colors.unreadBorder : null,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 11,
          children: [
            IconBox(_iconOf(notification.type), size: 34, strong: unread),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  Text(
                    notification.body,
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                  Text(
                    Formats.time(Formats.turkey(notification.createdAt)),
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconOf(NotificationType type) => switch (type) {
    NotificationType.bookingConfirmed => LucideIcons.check,
    NotificationType.bookingCancelled ||
    NotificationType.adCancelled ||
    NotificationType.bookingCancelledForBusiness => LucideIcons.x,
    NotificationType.refundIssued => LucideIcons.banknote,
    NotificationType.reviewReplied => LucideIcons.messageCircle,
    NotificationType.joinRequestReceived => LucideIcons.userPlus,
    NotificationType.participantLeft ||
    NotificationType.participantRemoved => LucideIcons.userMinus,
    NotificationType.joinRequestAccepted => LucideIcons.userCheck,
    NotificationType.joinRequestRejected => LucideIcons.userX,
    NotificationType.newBooking => LucideIcons.calendar,
    NotificationType.applicationDecided => LucideIcons.store,
    NotificationType.newReview => LucideIcons.star,
  };
}
