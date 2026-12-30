import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/payment_screen.dart';
import '../../support/pitch_page_screen.dart';
import '../../support/test_app.dart';

const _title = 'Ödemeden çıkılsın mı?';
const _release = 'Saati bırak';

Future<TestApp> _openExit(WidgetTester tester, {Map<String, dynamic> hold = const {}}) async {
  final app = await openPayment(tester, hold: hold);
  await app.back(tester);
  expect(tester.sheet, _title);
  return app;
}

Future<void> _tapRelease(WidgetTester tester) async {
  await tester.tap(tester.button(_release));
  await tester.pump(const Duration(milliseconds: 300));
}

/// FR-28: ödemeden çıkış.
void main() {
  testWidgets('geri simgesi onay sorar; vazgeçince istek gitmez, girilenler kalır', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(tester.sheet, _title);
    expect(
      find.text(
        'Saati senin için 5 dakikalığına ayırdık. Çıkarsan saat hemen boşalır ve başkası '
        'alabilir.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(tester.widget<PrimaryButton>(tester.button(_release)).danger, isTrue);

    await tester.tap(find.text('Ödemeye devam et'));
    await tester.pumpAndSettle();
    expect(tester.sheet, isNull);
    expect(app.location, paymentLocation);
    expect(app.fakeApi.requests, isEmpty);
    expect(tester.textOf('Kart numarası'), '4111 1111 1111 1111');
  });

  testWidgets('bırakınca saha sayfası açılır ve saatler yenilenir', (tester) async {
    final app = await _openExit(tester);
    app.fakeApi
      ..reply(204)
      ..reply(200, daySlotsJson());
    await tester.submit(_release);
    expect(app.location, '/pitches/4');
    expect(app.canPop, isTrue);
    expect(app.fakeApi.log, ['DELETE $releasePath', 'GET $pitchPath', 'GET $slotsPath']);
  });

  testWidgets('bağlantı yoksa pencere açık kalır, yeniden denenir', (tester) async {
    final app = await _openExit(tester);
    app.fakeApi.offline();
    await tester.submit(_release);
    expect(tester.sheet, _title);
    expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
    app.fakeApi
      ..reply(204)
      ..reply(200, daySlotsJson());
    await tester.submit(_release);
    expect(app.location, '/pitches/4');
  });

  testWidgets('o sırada ödeme alınmışsa kesinleştiği görünür', (tester) async {
    final app = await _openExit(tester);
    app.fakeApi.error('BOOKING_ALREADY_PAID', status: 409);
    await tester.submit(_release);
    expect(tester.sheet, isNull);
    expect(tester.result, 'Rezervasyonun kesinleşti');
    expect(app.location, paymentLocation);
  });

  testWidgets('pencere açıkken süre dolarsa yalnız pencere kapanır', (tester) async {
    final app = await _openExit(tester);
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SheetFrame), findsNothing);
    expect(tester.result, 'Süre doldu');
    expect(app.location, paymentLocation);
    expect(app.fakeApi.requests, isEmpty);
  });

  testWidgets('test kartları penceresi de süre dolunca kapanır', (tester) async {
    final app = await openPayment(tester);
    await tester.tapOnText(find.textRange.ofSubstring('Test kartları'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SheetFrame), findsNothing);
    expect(tester.result, 'Süre doldu');
    expect(app.location, paymentLocation);
  });

  testWidgets('kapatılan pencereden sonra süre dolarsa ekran yerinde kalır', (tester) async {
    final app = await _openExit(tester);
    await app.back(tester);
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(tester.result, 'Süre doldu');
    expect(app.location, paymentLocation);
  });

  group('bırakırken süre dolarsa', () {
    Future<(TestApp, HeldReply)> releasing(WidgetTester tester) async {
      final app = await _openExit(tester);
      final reply = app.fakeApi.hold();
      await _tapRelease(tester);
      await tester.pump(const Duration(minutes: 6));
      expect(tester.sheet, _title);
      expect(tester.result, isNull);
      return (app, reply);
    }

    testWidgets('başarıda Ödeme bir kez kapanır', (tester) async {
      final (app, reply) = await releasing(tester);
      app.fakeApi.reply(200, daySlotsJson());
      reply.reply(204);
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/4');
      expect(app.canPop, isTrue);
    });

    testWidgets('hatada pencere kapanır, "Süre doldu" görünür', (tester) async {
      final (app, reply) = await releasing(tester);
      reply.offline();
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.result, 'Süre doldu');
      expect(app.location, paymentLocation);
    });

    testWidgets('ödeme alınmışsa kesinleştiği görünür', (tester) async {
      final (app, reply) = await releasing(tester);
      reply.error('BOOKING_ALREADY_PAID', status: 409);
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.result, 'Rezervasyonun kesinleşti');
      expect(app.location, paymentLocation);
    });
  });
}
