import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/slot_text.dart';
import '../../models/calendar.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

enum SlotAction { addPhoneBooking, close }

/// Boş saatte yapılabilecek işler; seçileni döndürür, penceresini ekran açar.
Future<SlotAction?> showSlotSheet(
  BuildContext context,
  String pitchName,
  CalendarDay day,
  CalendarSlot slot,
) => showAppSheet(
  context,
  (context) => SheetFrame(SlotText.time(slot), [
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!day.published)
          const InfoBox(SlotText.notPublished)
        else if (slot.price == null)
          const InfoBox(SlotText.pricesMissing)
        else
          AppRow(
            LucideIcons.phone,
            'Telefon rezervasyonu gir',
            onTap: () => Navigator.pop(context, SlotAction.addPhoneBooking),
          ),
        AppRow(
          LucideIcons.lock,
          'Saati kapat',
          onTap: () => Navigator.pop(context, SlotAction.close),
        ),
      ],
    ),
  ], under: NoteText('$pitchName · Boş · ${SlotText.price(slot)}')),
);
