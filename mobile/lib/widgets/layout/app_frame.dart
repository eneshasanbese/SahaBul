import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Bütün uygulamayı sarar: yazının büyümesini ve ekranın yönünü sınırlar (FR-65).
class AppFrame extends StatefulWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  State<AppFrame> createState() => _AppFrameState();
}

class _AppFrameState extends State<AppFrame> {
  static const _maxTextScale = 1.3;
  static const _tabletShortestSide = 600;

  bool? _isTablet;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Katlanan telefon açılınca ekranı değişir; boyuta bağlanmak bunu haber verir.
    MediaQuery.sizeOf(context);
    // Uygulama bölünmüş ekranda dar olabilir; cihazın kendi ekranına bakılır.
    final display = View.of(context).display;
    final isTablet = display.size.shortestSide / display.devicePixelRatio >= _tabletShortestSide;
    if (isTablet == _isTablet) return;
    _isTablet = isTablet;
    SystemChrome.setPreferredOrientations(
      isTablet ? DeviceOrientation.values : [DeviceOrientation.portraitUp],
    );
  }

  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: _maxTextScale, child: widget.child);
}
