import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/formats.dart';
import '../buttons/primary_button.dart';
import '../cards/record_row.dart';
import '../text/body_text.dart';
import 'app_sheet.dart';
import 'sheet_frame.dart';

/// İşlemi engelleyen dolu saat. Zamanlar Türkiye saatidir.
class SlotConflict {
  SlotConflict.booking({
    required int this.id,
    required this.startsAt,
    required String customerName,
    required bool byPhone,
    required num price,
  }) : icon = byPhone ? LucideIcons.phone : LucideIcons.calendar,
       description =
           '$customerName · ${byPhone ? 'Telefon' : 'Uygulama'} · ${Formats.money(price)}';

  /// Ödemesi bekleyen saat; en geç [freeAt]'te boşalır.
  SlotConflict.pendingPayment({required this.startsAt, required DateTime freeAt})
    : id = null,
      icon = LucideIcons.timer,
      description = 'Ödeme bekliyor · En geç ${Formats.timeAt(freeAt)} boşalır';

  /// Rezervasyonun kimliği; ödeme bekleyen saatte yoktur.
  final int? id;
  final DateTime startsAt;
  final IconData icon;
  final String description;
}

/// Dokunulan rezervasyonun kimliğini, "Tamam" ile kapanırsa `null` döndürür.
Future<int?> showConflictSheet(
  BuildContext context,
  String title,
  String text,
  List<SlotConflict> conflicts,
) => showAppSheet<int>(
  context,
  (context) => SheetFrame(title, [
    BodyText(text),
    for (final SlotConflict(:id, :startsAt, :icon, :description) in conflicts)
      RecordRow(
        icon,
        Formats.shortDateTime(startsAt),
        description,
        onTap: id == null ? null : () => Navigator.pop(context, id),
      ),
  ], footer: PrimaryButton('Tamam', () => Navigator.pop(context))),
);
