import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../cards/app_card.dart';
import '../cards/app_row.dart';
import '../layout/lined_column.dart';

/// Açık adres, "ilçe / il" ve harita uygulamasını açan "Yol tarifi" (FR-23).
class AddressCard extends StatelessWidget {
  const AddressCard(this.address, this.place, this.onDirections, {super.key});

  static const _iconSize = 18.0;

  /// Yazının bir satırının yüksekliği; simge ilk satırın ortasında durur.
  static const _lineHeight = 20.0;

  final String address;

  /// "Kadıköy / İstanbul".
  final String place;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    LinedColumn([
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 11,
          children: [
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(_lineHeight),
              child: Icon(LucideIcons.mapPin, size: _iconSize, color: context.colors.textSecondary),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(address), Text(place)],
              ),
            ),
          ],
        ),
      ),
      AppRow(LucideIcons.navigation, 'Yol tarifi', kind: AppRowKind.external, onTap: onDirections),
    ]),
  );
}
