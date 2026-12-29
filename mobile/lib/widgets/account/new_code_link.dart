import 'package:flutter/widgets.dart';

import '../../core/countdown.dart';
import '../text/app_link.dart';

/// "Yeni kod iste"; süre dolana kadar pasiftir ve kalan süreyi yazar.
class NewCodeLink extends StatelessWidget {
  const NewCodeLink(this.countdown, this.onTap, {super.key});

  final Countdown countdown;

  /// İstek sürerken `null`.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: ListenableBuilder(
      listenable: countdown,
      builder: (_, _) => countdown.seconds > 0
          ? AppLink('Yeni kod iste (${countdown.label})', null)
          : AppLink('Yeni kod iste', onTap),
    ),
  );
}
