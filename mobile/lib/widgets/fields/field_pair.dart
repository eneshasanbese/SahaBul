import 'package:flutter/widgets.dart';

import '../layout/part_spacing.dart';
import 'field_message.dart';

/// Yan yana iki alan; dar ekranda ve büyük yazıda alt alta dizilir (FR-65).
class FieldPair extends StatelessWidget {
  const FieldPair(this.first, this.second, {super.key, this.helper, this.error});

  static const _narrowScreen = 360;

  final Widget first;
  final Widget second;

  /// İki alanın ortak yardım ve hata yazısı.
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final stacked =
        MediaQuery.sizeOf(context).width < _narrowScreen ||
        MediaQuery.textScalerOf(context).scale(1) > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stacked) ...[
          first,
          SizedBox(height: PartSpacing.gapOf(context)),
          second,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(child: first),
              Expanded(child: second),
            ],
          ),
        FieldMessage(helper: helper, error: error),
      ],
    );
  }
}
