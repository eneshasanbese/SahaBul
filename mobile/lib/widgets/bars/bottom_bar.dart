import 'package:flutter/widgets.dart';

import '../buttons/primary_button.dart';
import 'bottom_panel.dart';

/// Ekranın altında sabit duran ana düğme.
class BottomBar extends StatelessWidget {
  const BottomBar(this.button, {super.key});

  final PrimaryButton button;

  @override
  Widget build(BuildContext context) => BottomPanel(child: button);
}
