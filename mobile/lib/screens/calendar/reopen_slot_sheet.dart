import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/slot_text.dart';
import '../../models/calendar.dart';
import '../../providers/calendar_day_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/sheets/confirm_sheet.dart';

/// Onay alıp kapalı [slot]'u yeniden açar (FR-20).
Future<void> showReopenSlotSheet(
  BuildContext context,
  CalendarDayProvider provider,
  String pitchName,
  CalendarSlot slot,
) async {
  var notBookable = false;
  await showConfirmSheet(
    context,
    'Saat açılsın mı?',
    '$pitchName, ${SlotText.time(slot)}. Oyuncular bu saati yeniden ayırabilir.',
    'Saati aç',
    'Vazgeç',
    () async {
      try {
        await provider.reopen(slot.closureId!);
      } on ApiError catch (error) {
        notBookable = error.hasCode('SLOT_NOT_BOOKABLE');
        if (!notBookable && !error.ownerSuspended) rethrow;
      }
      return true;
    },
    danger: false,
  );
  if (!context.mounted) return;
  provider.afterSheet();
  if (notBookable) AppStrip.info(context, SlotText.notBookable);
}
