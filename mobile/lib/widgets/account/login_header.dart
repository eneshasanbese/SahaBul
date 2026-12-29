import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../layout/content_width.dart';

/// Giriş ekranının üstü: ad, slogan ve saha çizgisi. Durum çubuğunun arkasına uzar.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  static const _height = 170.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statusBar = MediaQuery.paddingOf(context).top;
    // Ekran kayınca başlıkla birlikte bu ayar da kalkar, simgeler okunur kalır.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay(Brightness.dark),
      child: ColoredBox(
        color: colors.brandBackground,
        child: ContentWidth(
          child: CustomPaint(
            painter: _PitchLine(colors.brandLine, statusBar),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: statusBar + _height),
              child: Padding(
                padding: EdgeInsets.fromLTRB(18, statusBar + 34, 18, 0),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: colors.onBrand),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: const Text(
                          'SahaBul',
                          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Text('Boş saati gör, yerini ayırt.'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sağda orta çizgi, ortasında daire ve nokta.
class _PitchLine extends CustomPainter {
  const _PitchLine(this.color, this.top);

  static const _fromRight = 54.0;
  static const _circleRadius = 44.0;
  static const _dotRadius = 3.0;

  final Color color;

  /// Durum çubuğunun yüksekliği; dairenin ortası onun altında kalan yerin ortasıdır.
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - _fromRight, (top + size.height) / 2);
    final line = Paint()
      ..color = color.withValues(alpha: 1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas
      // Saydamlık bütüne verilir; yoksa çizgilerin kesiştiği yerler koyu görünür.
      ..saveLayer(Offset.zero & size, Paint()..color = Colors.black.withValues(alpha: color.a))
      ..drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), line)
      ..drawCircle(center, _circleRadius, line)
      ..drawCircle(center, _dotRadius, Paint()..color = line.color)
      ..restore();
  }

  @override
  bool shouldRepaint(_PitchLine oldDelegate) =>
      color != oldDelegate.color || top != oldDelegate.top;
}
