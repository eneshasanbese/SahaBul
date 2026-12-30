import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../states/status_view.dart';

/// İşletmenin sahibi askıdayken çalışanın gördüğü durum (FR-70).
class OwnerSuspendedView extends StatelessWidget {
  const OwnerSuspendedView({super.key});

  @override
  Widget build(BuildContext context) => const StatusView(
    LucideIcons.lock,
    'İşletme sahibinin hesabı askıda',
    'Saha bilgileri şu an görüntülenemez ve değiştirilemez.',
  );
}
