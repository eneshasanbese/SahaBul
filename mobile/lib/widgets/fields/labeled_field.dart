import 'package:flutter/widgets.dart';

import 'field_label.dart';
import 'field_message.dart';

/// Başlık, kutu ve altındaki yardım veya hata yazısı.
class LabeledField extends StatelessWidget {
  const LabeledField(this.label, this.box, {super.key, this.helper, this.error, this.counter});

  final String label;
  final Widget box;
  final String? helper;
  final String? error;
  final String? counter;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FieldLabel(label),
      box,
      FieldMessage(helper: helper, error: error, trailing: counter),
    ],
  );
}
