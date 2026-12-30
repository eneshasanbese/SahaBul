import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../models/booking_conflict.dart';
import 'conflict_sheet.dart';

/// İşlemi engelleyen kayıtları gösterir; dokunulan rezervasyonun ayrıntısını açar (FR-21).
Future<void> showBookingConflicts(
  BuildContext context,
  String title,
  String text,
  List<BookingConflict> conflicts,
) async {
  final bookingId = await showConflictSheet(context, title, text, [
    for (final conflict in conflicts) _slotOf(conflict),
  ]);
  if (bookingId != null && context.mounted) context.push(AppRoutes.booking(bookingId));
}

SlotConflict _slotOf(BookingConflict conflict) {
  final startsAt = Formats.turkey(conflict.startsAt);
  if (conflict.holdExpiresAt case final freeAt?) {
    return SlotConflict.pendingPayment(startsAt: startsAt, freeAt: Formats.turkey(freeAt));
  }
  return SlotConflict.booking(
    id: conflict.bookingId,
    startsAt: startsAt,
    customerName: conflict.customerName,
    byPhone: conflict.byPhone,
    price: conflict.price,
  );
}
