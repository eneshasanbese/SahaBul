import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';
import '../../support/test_app.dart';

void main() {
  const windowClosed = 'Maça 3 saatten az kaldığı için iptal edilemez.';
  const connectionLost = 'Bağlantı kurulamadı. Yeniden dene.';
  final sheet = find.byType(SheetFrame);

  Finder inSheet(String text) =>
      find.descendant(of: sheet, matching: find.text(text, findRichText: true));

  Future<TestApp> openCancel(
    WidgetTester tester,
    Map<String, dynamic> booking, {
    Visitor visitor = Visitor.player,
  }) async {
    final app = await openBooking(tester, booking, visitor: visitor);
    await tester.tapRow(cancelRow);
    expect(sheet, findsOneWidget);
    return app;
  }

  Future<void> giveUp(WidgetTester tester) async {
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  }

  List<String> requests(TestApp app) => [for (final request in app.fakeApi.requests) '$request'];

  /// İşletmenin gördüğü iptal edilmiş rezervasyon.
  Map<String, dynamic> staffCancelled({String name = 'Örnek Sahip', String reason = 'Bakım'}) =>
      staffBookingJson({
        'status': 'CANCELLED',
        'cancellable': false,
        'cancellation': cancellationJson(role: 'OWNER', name: name, reason: reason),
      });

  group('FR-41: oyuncunun iptali', () {
    testWidgets('pencere iadeyi söyler; istek gövdesiz gider, ekran cevapla değişir', (
      tester,
    ) async {
      final app = await openCancel(tester, playerBookingJson());
      expect(tester.widget<SheetFrame>(sheet).title, 'Rezervasyonu iptal et');
      expect(inSheet('Merkez Halı Saha · A Sahası\nPzt 28 Aralık, 21:00–22:00'), findsOneWidget);
      expect(inSheet('Ücretin tamamı, 1.500 TL, kartına iade edilir.'), findsOneWidget);
      expect(find.text('Gerekçe'), findsNothing);
      expect(tester.widget<PrimaryButton>(tester.button(cancelButton)).danger, isTrue);

      final held = app.fakeApi.hold();
      await tester.submit(cancelButton, settle: false);
      expect(tester.isBusy(cancelButton), isTrue);
      await tester.tap(find.text('Vazgeç'));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(sheet, findsOneWidget);

      held.reply(200, cancelledBookingJson(role: 'PLAYER'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(requests(app), ['POST $cancelPath']);
      expect(app.fakeApi.requests.single.body, isNull);
      expect(tester.status.$1, 'İptal edildi');
      expect(tester.info.last.first, ('İade tutarı', '1.500 TL'));
    });

    testWidgets('"Vazgeç" istek göndermez ve ekranı yenilemez', (tester) async {
      final app = await openCancel(tester, playerBookingJson());
      await giveUp(tester);
      expect(app.fakeApi.requests, isEmpty);
      expect(tester.rows, contains(cancelRow));
    });

    testWidgets('süre dolduysa pencerede yazar; kapanınca satırın yerine not gelir', (
      tester,
    ) async {
      final app = await openCancel(tester, playerBookingJson());
      app.fakeApi.error('CANCEL_WINDOW_CLOSED');
      await tester.submit(cancelButton);
      expect(inSheet(windowClosed), findsOneWidget);

      app.fakeApi.reply(200, playerBookingJson({'cancellable': false}));
      await giveUp(tester);
      expect(requests(app), ['POST $cancelPath', 'GET $bookingPath']);
      expect(tester.rows, isNot(contains(cancelRow)));
      expect(find.text(windowClosed), findsOneWidget);
    });

    testWidgets('işletme önce iptal ettiyse pencere yazısız kapanır, gerekçesi görünür', (
      tester,
    ) async {
      final app = await openCancel(tester, playerBookingJson());
      app.fakeApi
        ..error('BOOKING_ALREADY_CANCELLED', status: 409)
        ..reply(200, cancelledBookingJson(reason: 'Zemin bakımı'));
      await tester.submit(cancelButton);
      expect(sheet, findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(requests(app), ['POST $cancelPath', 'GET $bookingPath']);
      expect(tester.info.first.skip(1), [
        ('İptal eden', 'İşletme, 26 Aralık'),
        ('Gerekçe', 'Zemin bakımı'),
      ]);
    });

    testWidgets('son hâli okunamazsa pencere açık kalır ve o hata yazar', (tester) async {
      final app = await openCancel(tester, playerBookingJson());
      app.fakeApi
        ..error('BOOKING_ALREADY_CANCELLED', status: 409)
        ..offline();
      await tester.submit(cancelButton);
      expect(inSheet(connectionLost), findsOneWidget);
      expect(tester.status.$1, 'Kesinleşti');
    });

    testWidgets('bağlantı koptuktan sonra yeniden basınca gerçek durum görünür', (tester) async {
      final app = await openCancel(tester, playerBookingJson());
      app.fakeApi.offline();
      await tester.submit(cancelButton);
      expect(inSheet(connectionLost), findsOneWidget);

      app.fakeApi
        ..error('BOOKING_ALREADY_CANCELLED', status: 409)
        ..reply(200, cancelledBookingJson(role: 'PLAYER'));
      await tester.submit(cancelButton);
      expect(sheet, findsNothing);
      expect(tester.info.first.last, ('İptal eden', 'Sen, 26 Aralık'));
      // İptal görüldüğü için ayrıca yenilenmez.
      expect(requests(app), ['POST $cancelPath', 'POST $cancelPath', 'GET $bookingPath']);
    });

    testWidgets('bağlantı koptuktan sonra vazgeçince de gerçek durum görünür', (tester) async {
      final app = await openCancel(tester, playerBookingJson());
      app.fakeApi.offline();
      await tester.submit(cancelButton);
      app.fakeApi.reply(200, cancelledBookingJson(role: 'PLAYER'));
      await giveUp(tester);
      expect(tester.status.$1, 'İptal edildi');
    });

    testWidgets('iptalden önce başlamış yenilemenin geç cevabı ekranı değiştirmez', (tester) async {
      final app = await openBooking(tester, playerBookingJson());
      await tester.tapRow('Saha sayfası');
      final late = app.fakeApi.hold();
      await app.back(tester);
      await tester.tapRow(cancelRow);
      app.fakeApi.reply(200, cancelledBookingJson(role: 'PLAYER'));
      await tester.submit(cancelButton);
      late.reply(200, playerBookingJson());
      await tester.pumpAndSettle();
      expect(tester.status.$1, 'İptal edildi');
    });
  });

  group('FR-42: işletmenin ve yöneticinin iptali', () {
    for (final visitor in const [Visitor.owner, Visitor.employee, Visitor.admin]) {
      testWidgets('${visitor.name}: gerekçe boşlukları atılıp gider, ekran iptal edilir', (
        tester,
      ) async {
        final app = await openCancel(tester, staffBookingJson(), visitor: visitor);
        expect(inSheet('A Sahası, Pzt 28 Aralık, 21:00–22:00'), findsOneWidget);
        expect(inSheet('Neden iptal ediyorsun?'), findsOneWidget);
        expect(inSheet('0/500'), findsOneWidget);
        expect(inSheet('Oyuncuya 1.500 TL iade edilir ve bildirim gider.'), findsOneWidget);

        await tester.enter('Gerekçe', '  Zemin bakımı ');
        app.fakeApi.reply(200, staffCancelled(reason: 'Zemin bakımı'));
        await tester.submit(cancelButton);
        expect(sheet, findsNothing);
        expect(requests(app), ['POST $staffCancelPath']);
        expect(app.fakeApi.requests.single.body, {'reason': 'Zemin bakımı'});
        expect(tester.info.last.skip(2), [
          ('İptal eden', 'Örnek Sahip, 26 Aralık'),
          ('Gerekçe', 'Zemin bakımı'),
        ]);
      });
    }

    testWidgets('telefon rezervasyonunda iade yapılmadığı yazar', (tester) async {
      await openCancel(tester, phoneBookingJson(), visitor: Visitor.owner);
      expect(inSheet('Telefon rezervasyonunda uygulamadan iade yapılmaz.'), findsOneWidget);
    });

    testWidgets('boş veya yalnız boşluk gerekçede istek gitmez; yazınca hata kalkar', (
      tester,
    ) async {
      final app = await openCancel(tester, staffBookingJson(), visitor: Visitor.owner);
      await tester.submit(cancelButton);
      expect(tester.errorOf('Gerekçe'), 'Gerekçeyi yaz.');
      await tester.enter('Gerekçe', '   ');
      await tester.submit(cancelButton);
      expect(tester.errorOf('Gerekçe'), 'Gerekçeyi yaz.');

      await tester.enter('Gerekçe', 'Bakım');
      await tester.pump();
      expect(tester.errorOf('Gerekçe'), isNull);
      await giveUp(tester);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('maç başladıysa pencerede yazar, gerekçe kalır; kapanınca ekran yenilenir', (
      tester,
    ) async {
      final app = await openCancel(tester, staffBookingJson(), visitor: Visitor.owner);
      await tester.enter('Gerekçe', 'Bakım');
      app.fakeApi.error('MATCH_STARTED');
      await tester.submit(cancelButton);
      expect(inSheet('Maç başladığı için iptal edilemez.'), findsOneWidget);
      expect(tester.textOf('Gerekçe'), 'Bakım');

      app.fakeApi.reply(200, staffBookingJson({'cancellable': false, 'started': true}));
      await giveUp(tester);
      expect(requests(app).last, 'GET $bookingPath');
      expect(tester.rows, isNot(contains(cancelRow)));
    });

    testWidgets('backend\'in gerekçe hatası alanda yazar', (tester) async {
      final app = await openCancel(tester, staffBookingJson(), visitor: Visitor.owner);
      await tester.enter('Gerekçe', 'Bakım');
      app.fakeApi.error('VALIDATION_FAILED', status: 400, fields: {'reason': 'Gerekçe uygunsuz.'});
      await tester.submit(cancelButton);
      expect(tester.errorOf('Gerekçe'), 'Gerekçe uygunsuz.');
      expect(inSheet('Bir sorun oluştu. Yeniden dene.'), findsNothing);
    });

    testWidgets('oyuncu önce iptal ettiyse pencere yazısız kapanır', (tester) async {
      final app = await openCancel(tester, staffBookingJson(), visitor: Visitor.owner);
      await tester.enter('Gerekçe', 'Bakım');
      app.fakeApi
        ..error('BOOKING_ALREADY_CANCELLED', status: 409)
        ..reply(
          200,
          staffBookingJson({
            'status': 'CANCELLED',
            'cancellable': false,
            'cancellation': cancellationJson(role: 'PLAYER', name: 'Örnek Müşteri'),
          }),
        );
      await tester.submit(cancelButton);
      expect(sheet, findsNothing);
      expect(tester.info.last.last, ('İptal eden', 'Örnek Müşteri, 26 Aralık'));
    });
  });

  testWidgets('pencere açıkken oturum düşerse Giriş açılır, hata oluşmaz', (tester) async {
    final app = await openCancel(tester, playerBookingJson());
    app.fakeApi.offline();
    await tester.submit(cancelButton);
    final held = app.fakeApi.hold();
    await tester.submit(cancelButton, settle: false);
    // Kapanan pencere rezervasyonu bir kez daha ister; cevabı hiçbir şeyi değiştirmez.
    app.fakeApi.error('UNAUTHENTICATED', status: 401);
    await app.session.expire(TestApp.sessionToken);
    await tester.pump(const Duration(seconds: 1));
    held.offline();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
  });
}
