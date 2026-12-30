import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../states/status_view.dart';

/// Oyunculara görünmeyen sahanın durumu.
class PitchHiddenView extends StatelessWidget {
  const PitchHiddenView({super.key});

  @override
  Widget build(BuildContext context) => const StatusView(
    LucideIcons.landPlot,
    'Saha şu an yayında değil',
    'Başka bir saha seçebilirsin.',
  );
}
