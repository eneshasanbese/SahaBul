import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/payment_screen.dart';
import '../../support/test_app.dart';

const _asking = 'Ödemenin sonucunu soruyoruz';
const _unknown = 'Ödemenin sonucu öğrenilemedi';
const _paid = 'Rezervasyonun kesinleşti';
const _retry = Duration(seconds: 3);

/// Cevabı gelmeyen ödemeden sonra sonucun ilk kez sorulduğu an; cevabı bekletilir.
Future<(TestApp, HeldReply)> _losePayment(WidgetTester tester, {bool offline = true}) async {
  final app = await openPayment(tester);
  await tester.fillCard();
  offline ? app.fakeApi.offline() : app.fakeApi.reply(500);
  final asked = app.fakeApi.hold();
  await tester.tapPay();
  return (app, asked);
}

void main() {
  for (final offline in [true, false]) {
    testWidgets('FR-38: ${offline ? 'bağlantı kopunca' : '500 gelince'} sonuç aynı kimlikle '
        'sorulur, geri tuşu işlemez', (tester) async {
      final (app, asked) = await _losePayment(tester, offline: offline);
      final view = tester.widget<StatusView>(find.byType(StatusView));
      expect(view.title, _asking);
      expect(view.text, 'Bağlantı koptu. Bağlantı gelince sonucu öğreneceğiz…');
      expect(find.byType(SmallSpinner), findsOneWidget);
      expect(find.byType(SelectionBar), findsNothing);
      expect(tester.back, HeaderBack.none);

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.sheet, isNull);
      expect(app.location, paymentLocation);

      asked.offline();
      await tester.pump(const Duration(milliseconds: 100));
      final again = app.fakeApi.hold();
      await tester.pump(const Duration(seconds: 2));
      expect(app.fakeApi.askedIds, hasLength(1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(app.fakeApi.askedIds, hasLength(2));
      expect(app.fakeApi.askedIds.toSet(), app.fakeApi.paymentIds.toSet());
      expect(app.fakeApi.paymentIds, hasLength(1));

      again.reply(200, succeededJson);
      await tester.pumpAndSettle();
      expect(tester.result, _paid);
      expect(app.fakeApi.paymentIds, hasLength(1));
    });
  }

  testWidgets('FR-37: ret öğrenilirse form bilgilerle geri gelir, nedeni yazar', (tester) async {
    final (app, asked) = await _losePayment(tester);
    asked.reply(200, declinedJson('INSUFFICIENT_FUNDS'));
    await tester.pumpAndSettle();
    expect(tester.result, isNull);
    expect(tester.errorOf('Kart numarası'), 'Bakiye yetersiz. Başka bir kartla dene.');
    expect(tester.textOf('Kart numarası'), '4111 1111 1111 1111');
    expect(tester.textOf('CVV'), '123');
    expect(find.byType(SnackBar), findsNothing);
    expect(app.fakeApi.requests, hasLength(2));
  });

  testWidgets('ödeme alınmamışsa form ve şerit gelir; "Yeniden dene" yeni kimlikle öder', (
    tester,
  ) async {
    final (app, asked) = await _losePayment(tester);
    asked.error('NOT_FOUND', status: 404);
    await tester.pumpAndSettle();
    expect(tester.result, isNull);
    expect(tester.textOf('Kart üzerindeki isim'), ' Örnek Oyuncu ');
    expect(stripText('Ödeme alınmadı.'), findsOneWidget);

    app.fakeApi.reply(200, succeededJson);
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(app.fakeApi.paymentIds.toSet(), hasLength(2));
    expect(tester.result, _paid);
  });

  testWidgets('sorulurken süre dolarsa sonuç beklenir; alınmamışsa "Süre doldu", şerit yok', (
    tester,
  ) async {
    final (_, asked) = await _losePayment(tester);
    await tester.pump(const Duration(minutes: 6));
    expect(tester.result, _asking);
    asked.error('NOT_FOUND', status: 404);
    await tester.pumpAndSettle();
    expect(tester.result, 'Süre doldu');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('30 saniye öğrenilemezse yazar; "Yeniden sor" aynı kimliği kullanır', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    for (var i = 0; i < 12; i++) {
      app.fakeApi.offline();
    }
    await tester.tapPay();
    for (var i = 0; i < 9; i++) {
      await tester.pump(_retry);
      expect(tester.result, _asking);
    }
    await tester.pump(_retry);
    await tester.pump();
    expect(tester.result, _unknown);
    expect(app.fakeApi.askedIds, hasLength(11));
    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect(view.icon, LucideIcons.wifiOff);
    expect(view.text, 'İnternetini kontrol edip yeniden sor.');
    expect(tester.back, HeaderBack.none);

    await tester.pump(const Duration(minutes: 6));
    await app.back(tester);
    expect(tester.result, _unknown);
    expect(app.location, paymentLocation);
    expect(app.fakeApi.askedIds, hasLength(11));

    final asked = app.fakeApi.hold();
    // İki hızlı dokunuş tek soru gönderir.
    await tester.tap(tester.button('Yeniden sor'));
    await tester.submit('Yeniden sor', settle: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.result, _asking);
    asked.offline();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.result, _asking);
    app.fakeApi.reply(200, succeededJson);
    await tester.pump(_retry);
    await tester.pumpAndSettle();
    expect(tester.result, _paid);
    expect(app.fakeApi.askedIds.toSet(), app.fakeApi.paymentIds.toSet());
    expect(app.fakeApi.paymentIds, hasLength(1));
  });

  testWidgets('"Yeniden sor"dan sonra ödeme alınmamışsa süre varken form gelir', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    for (var i = 0; i < 12; i++) {
      app.fakeApi.offline();
    }
    await tester.tapPay();
    for (var i = 0; i < 10; i++) {
      await tester.pump(_retry);
    }
    await tester.pump();
    app.fakeApi.error('NOT_FOUND', status: 404);
    await tester.submit('Yeniden sor');
    expect(tester.result, isNull);
    expect(stripText('Ödeme alınmadı.'), findsOneWidget);
  });

  for (final asking in [true, false]) {
    testWidgets('${asking ? 'sorarken' : 'öderken'} oturum düşerse Giriş açılır, istek '
        'yinelenmez', (tester) async {
      final app = await openPayment(tester);
      await tester.fillCard();
      if (asking) app.fakeApi.offline();
      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      await tester.tapPay();
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.login);
      expect(find.text('Ödeme alınmadı.'), findsNothing);
      await tester.pump(const Duration(seconds: 10));
      expect(app.fakeApi.requests, hasLength(asking ? 2 : 1));
    });
  }

  testWidgets('beklerken oturum başka istekle düşerse sorma durur', (tester) async {
    final (app, asked) = await _losePayment(tester);
    asked.offline();
    await tester.pump(const Duration(milliseconds: 100));
    await app.session.expire(TestApp.sessionToken);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(app.location, AppRoutes.login);
    expect(app.fakeApi.askedIds, hasLength(1));
  });

  for (final (name, answer) in <(String, void Function(HeldReply))>[
    ('ret', (paying) => paying.reply(200, declinedJson('CARD_DECLINED'))),
    ('hata', (paying) => paying.error('VALIDATION_FAILED', fields: {'cvv': 'CVV 3 hane olmalı.'})),
    ('bağlantı kopması', (paying) => paying.offline()),
  ]) {
    testWidgets('ekran kapandıktan sonra gelen cevap hata vermez: $name', (tester) async {
      final app = await openPayment(tester);
      await tester.fillCard();
      final paying = app.fakeApi.hold();
      await tester.tapPay();
      await app.session.expire(TestApp.sessionToken);
      await tester.pumpAndSettle();
      answer(paying);
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.login);
      expect(app.fakeApi.requests, hasLength(1));
    });
  }
}
