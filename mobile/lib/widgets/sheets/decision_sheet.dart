import 'package:flutter/widgets.dart';

import '../buttons/secondary_button.dart';
import '../buttons/secondary_button_pair.dart';
import 'app_sheet.dart';
import 'sheet_frame.dart';

enum SheetDecision { reject, approve }

/// İncelenen kaydın penceresi; seçilen kararla kapanır, onayını ekran ister.
///
/// [tag] başlığın altındaki not veya durum etiketidir. [reject] ve [approve]
/// düğmelerin yazısıdır; verilmezse pencere yalnız okunur.
Future<SheetDecision?> showDecisionSheet(
  BuildContext context,
  String title,
  List<Widget> children, {
  Widget? tag,
  String? reject,
  String? approve,
}) => showAppSheet<SheetDecision>(context, (context) {
  SecondaryButton button(String label, SheetDecision decision) =>
      SecondaryButton(label, () => Navigator.pop(context, decision));

  return SheetFrame(
    title,
    children,
    under: tag,
    gap: 13,
    aboveSection: 4,
    aboveChildren: 10,
    footer: reject == null || approve == null
        ? null
        : SecondaryButtonPair(
            button(reject, SheetDecision.reject),
            button(approve, SheetDecision.approve),
          ),
  );
});
