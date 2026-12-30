import 'package:flutter/widgets.dart';

import '../layout/line.dart';
import 'app_card.dart';
import 'booking_card_body.dart';

/// İlan ve istek kartının ortak düzeni: üstte maç, çizginin altında [children].
class AdCardFrame extends StatelessWidget {
  const AdCardFrame(this.match, this.children, {super.key, this.onTap});

  final BookingCardBody match;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: match),
        const Line(),
        Padding(
          padding: const EdgeInsets.only(top: 9, bottom: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 5,
            children: children,
          ),
        ),
      ],
    ),
  );
}
