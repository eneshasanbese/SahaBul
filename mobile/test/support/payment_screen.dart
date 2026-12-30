import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import 'fake_api.dart';
import 'form_tester.dart';
import 'pitch_page_screen.dart';
import 'test_app.dart';

const paymentPath = r'/bookings/:bookingId(\d+)/payment';
final paymentScreens = {paymentPath: screenBuilders[paymentPath]!};
const paymentLocation = '/bookings/40/payment';
const paidLocation = '/bookings/40';
const payPath = '/api/bookings/40/payments';
const releasePath = '/api/bookings/40/hold';
const pay = 'Öde';

/// Backend'in `PaymentResponse` cevapları.
const succeededJson = {'status': 'SUCCEEDED', 'declineReason': null};
Map<String, Object> declinedJson(String reason) => {'status': 'DECLINED', 'declineReason': reason};

/// Saha sayfasında 26 Aralık 21:00'i ayırıp Ödeme'yi açar, isteklerin kaydını boşaltır.
///
/// Saat 14.30'da başlar ve `tester.pump(süre)` ile ilerler. [hold], ayırmanın
/// cevabında değişen alanlardır.
Future<TestApp> openPayment(
  WidgetTester tester, {
  Map<String, dynamic> hold = const {},
  Size size = const Size(360, 1000),
}) async {
  final app = await openPitchPage(tester, size: size, screens: paymentScreens);
  useMovingClock(tester);
  await tester.tapHour('21:00');
  app.fakeApi.reply(201, {...holdJson, ...hold});
  await tester.tapReserve();
  expect(app.location, paymentLocation);
  app.fakeApi.requests.clear();
  return app;
}

/// `Countdown.now`'un gösterdiği andan başlayıp testin saatiyle ilerler.
void useMovingClock(WidgetTester tester) {
  final start = Countdown.now();
  final testStart = tester.binding.clock.now();
  Countdown.now = () => start.add(tester.binding.clock.now().difference(testStart));
}

extension PaymentTester on WidgetTester {
  Future<void> fillCard({
    String holder = ' Örnek Oyuncu ',
    String number = '4111111111111111',
    String expiry = '1230',
    String cvv = '123',
  }) async {
    await enter('Kart üzerindeki isim', holder);
    await enter('Kart numarası', number);
    await enter('Son kullanma', expiry);
    await enter('CVV', cvv);
    await pump();
  }

  /// "Öde"ye basar ve isteğin gitmesini bekler; işaret dönerken `pumpAndSettle` durmaz.
  Future<void> tapPay() async {
    await tap(button(pay));
    await pump();
    await pump(const Duration(milliseconds: 300));
  }

  /// İç başlıktaki geri simgesinin hâli.
  HeaderBack get back => widget<InnerHeader>(find.byType(InnerHeader)).back;

  /// Sonuç görünümünün başlığı; form duruyorsa `null`.
  String? get result => widgetList<StatusView>(find.byType(StatusView)).firstOrNull?.title;

  String? get sheet => widgetList<SheetFrame>(find.byType(SheetFrame)).firstOrNull?.title;

  /// Seçim çubuğundaki "Kalan süre" yazısı.
  String get timeLeft =>
      widgetList<Text>(find.byType(Text))
          .map((text) => text.textSpan?.toPlainText() ?? '')
          .singleWhere((text) => text.startsWith('Kalan süre'));
}

extension PaymentRequests on FakeApi {
  /// Ödeme isteklerinin kimlikleri.
  List<String> get paymentIds => [
    for (final request in requests)
      if (request.toString() == 'POST $payPath') (request.body! as Map)['requestId'] as String,
  ];

  /// Sonucu sorulan kimlikler.
  List<String> get askedIds => [
    for (final request in requests)
      if ('$request'.startsWith('GET $payPath/')) request.path.split('/').last,
  ];
}
