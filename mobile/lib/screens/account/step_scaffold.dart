import 'package:flutter/material.dart';

import '../../core/step_form_provider.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/step_line.dart';

/// Adımlı formun sayfası: başlık, "1/2" ve ilerleme çizgisi.
///
/// Geri simgesi ve telefonun geri tuşu önceki adımı, ilk adımda önceki ekranı açar.
class StepScaffold extends StatelessWidget {
  const StepScaffold(this.form, {super.key, required this.titles, required this.builder});

  final StepFormProvider form;

  /// Adımların başlıkları.
  final List<String> titles;
  final Widget Function(int step) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: form,
    builder: (_, _) {
      final step = form.step;
      return PopScope(
        canPop: step == 1,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) form.back();
        },
        child: Scaffold(
          body: Column(
            children: [
              InnerHeader(titles[step - 1], step: '$step/${titles.length}'),
              StepLine(titles.length, step),
              Expanded(
                // Her adım en üstten başlar.
                child: KeyedSubtree(key: ValueKey(step), child: builder(step)),
              ),
            ],
          ),
        ),
      );
    },
  );
}
