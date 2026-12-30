import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/app_menu.dart';
import 'package:sahabul/widgets/bars/app_strip.dart';
import 'package:sahabul/widgets/bars/bottom_bar.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/layout/form_body.dart';

import '../support/screen.dart';
import '../support/test_app.dart';

const _screen = SizedBox.expand(key: ValueKey('ekran'));

void main() {
  BuildContext screenContext(WidgetTester tester) => tester.element(find.byKey(_screen.key!));

  Rect stripRect(WidgetTester tester) => tester.getRect(
    find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first,
  );

  Future<void> showInfo(WidgetTester tester, String text, {GlobalKey? above}) async {
    AppStrip.info(screenContext(tester), text, above: above);
    await tester.pumpAndSettle();
  }

  testWidgets('alt menünün 12 üstünde, yanlardan 12 içeridedir', (tester) async {
    setScreen(tester, const Size(360, 640));
    setSystemBars(tester, top: 24, bottom: 24);
    final app = TestApp(screens: {AppRoutes.pitches: (_, _) => const SafeArea(child: _screen)});
    await app.pump(tester);
    await app.go(tester, AppRoutes.pitches);
    AppStrip.error(screenContext(tester), const ConnectionError(), onRetry: () {});
    await tester.pumpAndSettle();

    final menuTop = tester.getRect(find.byType(AppMenu)).top;
    expect(stripRect(tester), Rect.fromLTRB(12, menuTop - 12 - 48, 348, menuTop - 12));
  });

  testWidgets('oturum düşmesinde (401) hata şeridi çıkmaz', (tester) async {
    await pumpScreen(tester, const Scaffold(body: _screen));
    AppStrip.error(
      screenContext(tester),
      const ApiError(status: 401, code: 'UNAUTHENTICATED'),
      onRetry: () {},
    );
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-70: sahibin hesabı askıdayken hata şeridi çıkmaz', (tester) async {
    await pumpScreen(tester, const Scaffold(body: _screen));
    AppStrip.error(
      screenContext(tester),
      const ApiError(status: 403, code: 'OWNER_SUSPENDED'),
      onRetry: () {},
    );
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-65: 1000 genişlikte 576 genişlikte ve ortadadır', (tester) async {
    setScreen(tester, const Size(1000, 640));
    await pumpScreen(tester, const Scaffold(body: _screen));
    await showInfo(tester, 'Kaydedildi.');

    expect(stripRect(tester), const Rect.fromLTRB(212, 640 - 12 - 48, 788, 640 - 12));
  });

  testWidgets('seçim çubuğunun ve alt çubuğun 12 üstündedir', (tester) async {
    for (final bar in [
      SelectionBar(const Text('21:00'), '1.500 TL', PrimaryButton('Devam et', () {})),
      BottomBar(PrimaryButton('Davet et', () {})),
    ]) {
      await pumpScreen(tester, Scaffold(key: UniqueKey(), body: _screen, bottomNavigationBar: bar));
      await showInfo(tester, 'Kaydedildi.');
      expect(stripRect(tester).bottom, tester.getRect(find.byWidget(bar)).top - 12);
    }
  });

  testWidgets('above verilen şerit, hareket çubuğu olan telefonda da düğmenin 12 üstündedir', (
    tester,
  ) async {
    for (final bottomInset in [0.0, 24.0, 48.0]) {
      setScreen(tester, const Size(360, 640));
      setSystemBars(tester, top: 24, bottom: bottomInset);
      final button = GlobalKey();
      await pumpScreen(
        tester,
        Scaffold(
          key: UniqueKey(),
          body: SafeArea(
            top: false,
            child: FormBody(
              const [SizedBox(key: ValueKey('ekran'), height: 60)],
              bottom: PrimaryButton('Kaydet', () {}),
              bottomKey: button,
            ),
          ),
        ),
      );
      await showInfo(tester, 'Kaydedildi.', above: button);

      expect(
        stripRect(tester).bottom,
        moreOrLessEquals(tester.getRect(find.byKey(button)).top - 12, epsilon: 0.01),
        reason: '$bottomInset',
      );
    }
  });

  testWidgets('above verilen düğme ekranın dışındaysa ekranın altından 12 yukarıdadır', (
    tester,
  ) async {
    setScreen(tester, const Size(360, 640));
    final button = GlobalKey();
    await pumpScreen(
      tester,
      Scaffold(
        body: FormBody(
          const [SizedBox(key: ValueKey('ekran'), height: 700)],
          bottom: PrimaryButton('Kaydet', () {}),
          bottomKey: button,
        ),
      ),
    );
    await showInfo(tester, 'Kaydedildi.', above: button);

    expect(stripRect(tester).bottom, 640 - 12);
  });

  testWidgets('seçim çubuğunda hata olunca yalnız hata yazısı durur', (tester) async {
    await pumpComponent(
      tester,
      SelectionBar(
        const Text('21:00'),
        '1.500 TL',
        PrimaryButton('Devam et', () {}),
        error: 'Bu saat doldu.',
      ),
    );
    expect(find.text('Bu saat doldu.'), findsOneWidget);
    expect(find.text('21:00'), findsNothing);
    expect(find.text('1.500 TL'), findsNothing);
    expect(find.byType(PrimaryButton), findsNothing);
  });

  testWidgets('4 saniyede kalkar', (tester) async {
    await pumpScreen(tester, const Scaffold(body: _screen));
    await showInfo(tester, 'Kaydedildi.');
    await tester.pump(const Duration(milliseconds: 3600));
    await tester.pumpAndSettle();
    expect(find.text('Kaydedildi.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Kaydedildi.'), findsNothing);
  });

  testWidgets('yenisi eskisinin yerini alır', (tester) async {
    await pumpScreen(tester, const Scaffold(body: _screen));
    await showInfo(tester, 'birinci');
    await showInfo(tester, 'ikinci');
    expect(find.text('birinci'), findsNothing);
    expect(find.text('ikinci'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing, reason: 'eskisi geri gelmez');
  });

  testWidgets('hatanın yazısı; "Yeniden dene" şeridi kaldırıp işlemi yapar', (tester) async {
    await pumpScreen(tester, const Scaffold(body: _screen));
    var retries = 0;
    for (final (error, text, expected) in [
      (const ConnectionError(), null, 'Bağlantı kurulamadı.'),
      (const ServerError(), null, 'Bir sorun oluştu.'),
      (const ApiError(status: 409, code: 'BILINMEYEN'), null, 'Bir sorun oluştu.'),
      (const ConnectionError(), 'Fotoğraf yüklenemedi.', 'Fotoğraf yüklenemedi.'),
    ]) {
      AppStrip.error(screenContext(tester), error, text: text, onRetry: () => retries++);
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);

      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    }
    expect(retries, 4);
  });

  testWidgets('"Yeniden dene" sırasında çıkan yeni şerit kaybolmaz', (tester) async {
    await pumpScreen(tester, const Scaffold(body: _screen));
    final context = screenContext(tester);
    AppStrip.error(
      context,
      const ConnectionError(),
      onRetry: () => AppStrip.info(context, 'Kaydedildi.'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(find.text('Kaydedildi.'), findsOneWidget);
  });
}
