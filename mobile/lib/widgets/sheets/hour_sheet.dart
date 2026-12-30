import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import 'select_sheet.dart';

/// 00:00'dan 23:00'a bir tam saat seçtirir; seçilmezse `null` döndürür.
Future<int?> showHourSheet(BuildContext context, String title, {int? selected}) => showSelectSheet(
  context,
  title,
  () => [
    for (var hour = 0; hour < Duration.hoursPerDay; hour++) SelectOption(hour, Formats.hour(hour)),
  ],
  selected: selected,
);
