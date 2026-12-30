import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../buttons/primary_button.dart';
import '../fields/error_text.dart';
import 'bottom_panel.dart';

/// Seçimi, tutarı ve ana düğmeyi gösteren çubuk. [error] varsa yalnız o durur.
class SelectionBar extends StatelessWidget {
  const SelectionBar(this.selection, this.price, this.button, {super.key, this.error});

  final Widget selection;

  /// "1.500 TL" veya "kişi başı 150 TL".
  final String price;
  final PrimaryButton button;
  final String? error;

  @override
  Widget build(BuildContext context) => BottomPanel(
    child: error != null
        ? ErrorText(error!)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              // Sığmayan tutar alt satıra geçer.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  DefaultTextStyle.merge(
                    style: TextStyle(fontSize: 13, color: context.colors.textMuted),
                    child: selection,
                  ),
                  Text(price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
              button,
            ],
          ),
  );
}
