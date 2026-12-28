import 'package:flutter/widgets.dart';

/// Ekran alt menüyle veya geri tuşuyla yeniden görününce [onReturn]'ü çağırır.
///
/// İlk açılışta ve ekranın üstündeki pencere kapanınca çağırmaz.
class RefreshOnReturn extends StatefulWidget {
  const RefreshOnReturn({super.key, required this.onReturn, required this.child});

  final VoidCallback onReturn;
  final Widget child;

  @override
  State<RefreshOnReturn> createState() => _RefreshOnReturnState();
}

class _RefreshOnReturnState extends State<RefreshOnReturn> {
  bool _wasHidden = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Flutter, arkada kalan ekranın animasyonlarını durdurur; pencerenin
    // altındaki ekranınkiler sürer.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && _wasHidden) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onReturn();
      });
    }
    _wasHidden = !visible;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
