import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/row_card.dart';

/// "Rezervasyonu iptal et" satırı; yalnız iptal edilebilen rezervasyonda durur.
class CancelRow extends StatelessWidget {
  const CancelRow(this.onTap, {super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RowCard([
    AppRow(LucideIcons.x, 'Rezervasyonu iptal et', kind: AppRowKind.danger, onTap: onTap),
  ]);
}
