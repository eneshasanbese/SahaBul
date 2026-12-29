import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/theme/app_theme.dart';
import 'package:sahabul/widgets/layout/app_frame.dart';

/// Ekranın mantıksal boyutunu ve telefonun yazı boyutu ayarını değiştirir.
void setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Telefonun durum çubuğunun ve alttaki hareket çubuğunun kapladığı yer.
void setSystemBars(WidgetTester tester, {double top = 0, double bottom = 0}) {
  final bars = FakeViewPadding(top: top, bottom: bottom);
  tester.view.padding = bars;
  tester.view.viewPadding = bars;
}

/// [screen]'i yönlendirme ve provider olmadan, uygulamadaki çerçevesiyle çizer.
Future<void> pumpScreen(WidgetTester tester, Widget screen, {ThemeData? theme}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        themeAnimationDuration: Duration.zero,
        builder: (_, child) => AppFrame(child: child!),
        home: screen,
      ),
    );

/// [component]'i boş bir ekranın üstüne koyar.
Future<void> pumpComponent(WidgetTester tester, Widget component, {ThemeData? theme}) => pumpScreen(
  tester,
  Scaffold(
    body: Align(alignment: Alignment.topCenter, child: component),
  ),
  theme: theme,
);
