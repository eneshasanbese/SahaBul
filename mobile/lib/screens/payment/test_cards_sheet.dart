import 'package:flutter/widgets.dart';

import '../../widgets/layout/lined_column.dart';
import '../../widgets/payment/test_card_row.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/note_text.dart';

/// Ödemenin kabul ettiği kartlar ve sonuçları (docs/03, Ödeme).
const _testCards = {
  '4111 1111 1111 1111': 'Ödeme başarılı',
  '4000 0000 0000 9995': 'Bakiye yetersiz',
  '4000 0000 0000 0002': 'Kart reddedildi',
};

/// Dokunulan kartın numarasını döndürür (FR-40).
Future<String?> showTestCardsSheet(BuildContext context) => showAppSheet<String>(
  context,
  (context) => SheetFrame(
    'Test kartları',
    under: const NoteText(
      'Birine dokununca numarası kart alanına yazılır. Son kullanma için geçmemiş bir '
      'tarih, CVV için 3 hane yaz.',
    ),
    [
      LinedColumn([
        for (final MapEntry(key: number, value: result) in _testCards.entries)
          TestCardRow(number, result, () => Navigator.pop(context, number)),
      ]),
    ],
  ),
);
