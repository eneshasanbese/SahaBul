import 'package:flutter/widgets.dart';

/// Şikâyet bayrağını yazının sağ üst köşesine, düzeni değiştirmeden koyar.
///
/// Bayrağın dokunma alanı sola ve aşağı uzanır; [minHeight] alanın altının
/// kesilmediği en küçük yüksekliktir.
class FlagCorner extends StatelessWidget {
  const FlagCorner({super.key, required this.flag, required this.child});

  static const minHeight = 40.0;

  final Widget? flag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (flag == null) return child;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: Stack(
        children: [
          SizedBox(width: double.infinity, child: child),
          Positioned(top: 0, right: 0, child: flag!),
        ],
      ),
    );
  }
}
