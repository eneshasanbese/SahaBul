import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/icon_link.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import '../../support/ad_screens.dart';
import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

void main() {
  const noPosition = 'Mevki seç.';
  const noPair = 'Mevki seç ve kaç kişi aradığını yaz.';
  const badCount = 'Kişi sayısı 1 ile 10 arasında olmalı.';
  const noFee = 'Ücreti yaz. Ücretsizse 0 yaz.';
  const note = 'Not (isteğe bağlı)';
  const exitQuestion = 'Kaydetmeden çıkılsın mı?';
  const posted = 'POST $adsPath';
  const adJson = {'id': 9};
  final booking = playerBookingJson({
    'ad': {'id': 9, 'status': 'OPEN', 'openCount': 2},
    'adAllowed': false,
  });
  late TestApp app;

  Future<void> fillFirst(WidgetTester tester) =>
      tester.fillRow(1, position: 'Forvet', count: '2', fee: '150');

  String? feeError(WidgetTester tester, int row) => tester.rowError(row, 'Kişi başı ücret');

  /// Mevki ve kişi sayısı alanının kenarı hatalı mı.
  (bool, bool) borders(WidgetTester tester) => (
    tester.widget<SelectField>(tester.selectField('Mevki')).error != null,
    tester.rowError(1, 'Kaç kişi') != null,
  );

  group('FR-48: form', () {
    testWidgets('tek satırla, "Orta" seçili ve tutarsız kartla açılır; istek göndermez', (
      tester,
    ) async {
      app = await openNewAd(tester);
      expect(app.location, '/bookings/40/new-ad');
      expect(app.fakeApi.requests, isEmpty);
      final card = tester.widget<BookingCard>(find.byType(BookingCard));
      expect(
        (card.businessName, card.pitchLine, card.price, card.onTap),
        ('Merkez Halı Saha', 'A Sahası · Kadıköy', null, null),
      );
      expect(card.startsAt.hour, 21);
      expect(tester.rowTitles, ['1. satır']);
      expect(tester.level(1), 1);
      expect(tester.widget<SegmentedPicker>(find.byType(SegmentedPicker)).options, [
        'Başlangıç',
        'Orta',
        'İyi',
      ]);
      expect(find.text('Yalnız bilgidir; uygulama tahsil etmez.'), findsOneWidget);
      expect(find.text('0/500'), findsOneWidget);
      // FR-53
      expect(
        find.text('İsteğini kabul ettiğin oyuncularla birbirinizin telefon numarasını görürsünüz.'),
        findsOneWidget,
      );
      await tester.tap(tester.selectField('Mevki'));
      await tester.pumpAndSettle();
      expect(tester.options, ['Kaleci', 'Defans', 'Orta saha', 'Forvet', 'Fark etmez']);
    });

    testWidgets('satırlar sırasıyla, 0 ve kuruşlu ücretle, kırpılmış notla gider', (tester) async {
      app = await openNewAd(tester);
      await tester.fillRow(1, position: 'Kaleci', count: '1', fee: '0');
      await tester.addRow();
      await tester.fillRow(2, position: 'Fark etmez', count: '10', fee: '1.250,50');
      await tester.tap(tester.inRow(2, find.text('İyi')));
      await tester.enter(note, '  Erken gelin. ');
      app.fakeApi.reply(201, adJson);
      await tester.publish();
      expect(app.fakeApi.sent, [posted]);
      expect(app.fakeApi.requests.single.body, {
        'bookingId': 40,
        'note': 'Erken gelin.',
        'positions': [
          {'position': 'GOALKEEPER', 'level': 'INTERMEDIATE', 'neededCount': 1, 'feePerPerson': 0},
          {'position': 'ANY', 'level': 'ADVANCED', 'neededCount': 10, 'feePerPerson': 1250.5},
        ],
      });
    });

    testWidgets('boşluktan ibaret not null gider; kişi sayısına yalnız rakam yazılır', (
      tester,
    ) async {
      app = await openNewAd(tester);
      await tester.fillRow(1, position: 'Kaleci', count: '-2x', fee: '10');
      await tester.enter(note, '   ');
      app.fakeApi.reply(201, adJson);
      await tester.publish();
      final body = app.fakeApi.requests.single.body! as Map<String, dynamic>;
      expect(body['note'], isNull);
      expect((body['positions'] as List).single, containsPair('neededCount', 2));
    });

    testWidgets('en çok beş satır olur; tek satır silinmez', (tester) async {
      app = await openNewAd(tester, size: const Size(360, 2400));
      final remove = find.bySemanticsLabel(RegExp('satır, sil'));
      expect(remove, findsNothing);
      for (var i = 0; i < 4; i++) {
        await tester.addRow();
      }
      expect(tester.rowTitles, [for (var i = 1; i <= 5; i++) '$i. satır']);
      expect(find.widgetWithText(IconLink, 'Satır ekle'), findsNothing);
      expect(remove, findsNWidgets(5));
      await tester.removeRow(5);
      expect(find.widgetWithText(IconLink, 'Satır ekle'), findsOneWidget);
    });

    testWidgets('satır silinince kalanların değeri ve hatası kendi satırında kalır', (
      tester,
    ) async {
      app = await openNewAd(tester, size: const Size(360, 2400));
      await tester.fillRow(1, position: 'Kaleci', count: '1', fee: '10');
      await tester.addRow();
      await tester.fillRow(2, position: 'Defans', count: '2');
      await tester.addRow();
      await tester.fillRow(3, count: '11', fee: '30');
      await tester.publish();
      expect(app.fakeApi.requests, isEmpty);

      await tester.removeRow(1);
      expect(tester.rowTitles, ['1. satır', '2. satır']);
      expect(tester.pairError(1), isNull);
      expect(feeError(tester, 1), noFee);
      expect(tester.pairError(2), '$noPosition $badCount');
      expect(feeError(tester, 2), isNull);
      expect(find.text('Defans'), findsOneWidget);
      expect(
        [
          for (final row in [1, 2])
            tester.widget<EditableText>(tester.rowField(row, 'Kaç kişi')).controller.text,
        ],
        ['2', '11'],
      );
    });

    testWidgets('eksik alanda istek gitmez; düzelen alanın yazısı kalkar, diğerininki kalır', (
      tester,
    ) async {
      app = await openNewAd(tester);
      await tester.publish();
      expect(app.fakeApi.requests, isEmpty);
      expect(tester.pairError(1), noPair);
      expect(find.text(noPair), findsOneWidget);
      expect(borders(tester), (true, true));
      expect(feeError(tester, 1), noFee);

      await tester.fillRow(1, count: '2');
      expect(tester.pairError(1), noPosition);
      expect(borders(tester), (true, false));
      await tester.fillRow(1, count: '0', position: 'Forvet');
      expect(tester.pairError(1), isNull);
      await tester.publish();
      expect(tester.pairError(1), badCount);
      expect(borders(tester), (false, true));

      await tester.fillRow(1, fee: '123456789');
      expect(feeError(tester, 1), isNull);
      await tester.publish();
      expect(feeError(tester, 1), 'Geçerli bir ücret yaz.');
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('sayfa ikinci satırdaki ilk hatalı alana kayar', (tester) async {
      app = await openNewAd(tester, size: const Size(360, 640));
      await fillFirst(tester);
      await tester.addRow();
      await tester.fillRow(2, position: 'Kaleci', count: '1');
      await tester.addRow();
      await tester.addRow();
      await tester.publish();
      final header = tester.getRect(find.byType(InnerHeader)).bottom;
      final fee = tester.getRect(tester.inRow(2, tester.fieldOf('Kişi başı ücret')));
      expect(fee.top, greaterThanOrEqualTo(header));
      expect(fee.bottom, lessThanOrEqualTo(640));
    });
  });

  group('cevaplar', () {
    testWidgets('başarıda ilan açılır; geri basınca "İlanım" satırıyla ayrıntı görünür', (
      tester,
    ) async {
      app = await openNewAd(tester);
      await fillFirst(tester);
      app.fakeApi.reply(201, adJson);
      await tester.publish();
      expect(app.location, '/ads/9');

      app.fakeApi.reply(200, booking);
      await app.back(tester);
      expect(app.location, '/bookings/40');
      expect(tester.rows, containsAllInOrder(['Saha sayfası', 'İlanım', cancelRow]));
      expect(tester.rows, isNot(contains(openAdRow)));
    });

    testWidgets('bağlantı koptuktan sonra "Yeniden dene" var olan ilanı açar', (tester) async {
      app = await openNewAd(tester);
      await fillFirst(tester);
      app.fakeApi.offline();
      await tester.publish();
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(tester.rowTitles, ['1. satır']);
      app.fakeApi
        ..error('AD_ALREADY_OPEN', status: 409)
        ..reply(200, booking);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, [posted, posted, 'GET $bookingPath']);
      expect(app.location, '/ads/9');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('açık ilan rezervasyonda yoksa sunucu hatası şeridi çıkar', (tester) async {
      app = await openNewAd(tester);
      await fillFirst(tester);
      app.fakeApi
        ..error('AD_ALREADY_OPEN', status: 409)
        ..reply(200, playerBookingJson());
      await tester.publish();
      expect(stripText('Bir sorun oluştu.'), findsOneWidget);
      expect(app.location, '/bookings/40/new-ad');
    });

    for (final (code, status, text) in const [
      ('AD_WINDOW_CLOSED', 422, 'Maça 30 dakikadan az kaldığı için ilan açılamaz.'),
      ('BOOKING_ALREADY_CANCELLED', 409, 'Rezervasyon iptal edildiği için ilan açılamaz.'),
    ]) {
      testWidgets('$code: ekran sormadan kapanır, şerit çıkar, ayrıntı güncellenir', (
        tester,
      ) async {
        app = await openNewAd(tester);
        await fillFirst(tester);
        app.fakeApi
          ..error(code, status: status)
          ..reply(200, playerBookingJson({'adAllowed': false}));
        await tester.publish();
        expect(app.location, '/bookings/40');
        expect(app.fakeApi.sent, [posted, 'GET $bookingPath']);
        expect(stripText(text), findsOneWidget);
        expect(find.text('Yeniden dene'), findsNothing);
        expect(find.text(exitQuestion), findsNothing);
        expect(tester.rows, isNot(contains(openAdRow)));
      });
    }

    testWidgets('satır hatası kendi satırına, not hatası nota gider', (tester) async {
      app = await openNewAd(tester);
      await fillFirst(tester);
      await tester.addRow();
      await tester.fillRow(2, position: 'Kaleci', count: '1', fee: '10');
      app.fakeApi.error(
        'VALIDATION_FAILED',
        status: 400,
        fields: {'positions[1].feePerPerson': 'Ücret çok büyük.', 'note': 'Not uzun.'},
      );
      await tester.publish();
      expect(feeError(tester, 1), isNull);
      expect(feeError(tester, 2), 'Ücret çok büyük.');
      expect(tester.errorOf(note), 'Not uzun.');
      expect(find.byType(SnackBar), findsNothing);

      await tester.enter(note, 'Kısa');
      await tester.pump();
      expect(tester.errorOf(note), isNull);

      // Eski hata yeniden göndermeyi engellemez.
      app.fakeApi.reply(201, adJson);
      await tester.publish();
      expect(app.location, '/ads/9');
    });

    testWidgets('yalnız notun hatasında sayfa nota kayar', (tester) async {
      app = await openNewAd(tester, size: const Size(360, 300));
      await fillFirst(tester);
      app.fakeApi.error('VALIDATION_FAILED', status: 400, fields: {'note': 'Not uzun.'});
      await tester.publish();
      final field = tester.getRect(tester.fieldOf(note));
      expect(field.top, greaterThanOrEqualTo(tester.getRect(find.byType(InnerHeader)).bottom));
      expect(field.bottom, lessThanOrEqualTo(300));
    });

    for (final field in const ['positions', 'positions[4].feePerPerson', 'positions[0].id']) {
      testWidgets('ekranda olmayan "$field" hatası şerit çıkarır, yazılanlar kalır', (
        tester,
      ) async {
        app = await openNewAd(tester);
        await fillFirst(tester);
        app.fakeApi.error('VALIDATION_FAILED', status: 400, fields: {field: 'Hatalı.'});
        await tester.publish();
        expect(stripText('Bir sorun oluştu.'), findsOneWidget);
        expect(find.text('Forvet'), findsOneWidget);
      });
    }

    testWidgets('şerit çıktıktan sonra eksik formda eski hata yeniden yazmaz', (tester) async {
      app = await openNewAd(tester);
      await fillFirst(tester);
      app.fakeApi.offline();
      await tester.publish();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.fillRow(1, fee: '');
      await tester.publish();
      expect(find.byType(SnackBar), findsNothing);
      expect(app.fakeApi.sent, [posted]);
    });
  });

  group('çıkış', () {
    testWidgets('boş form sormadan kapanır', (tester) async {
      app = await openNewAd(tester);
      app.fakeApi.reply(200, playerBookingJson());
      await app.back(tester);
      expect(app.location, '/bookings/40');
    });

    final changes = <String, Future<void> Function(WidgetTester)>{
      'seviyesi değişen': (tester) => tester.tap(find.text('Başlangıç')),
      'boş satır eklenen': (tester) => tester.addRow(),
      'mevkisi seçilen': (tester) => tester.fillRow(1, position: 'Kaleci'),
      'kişi sayısı yazılan': (tester) => tester.fillRow(1, count: '2'),
      'ücreti yazılan': (tester) => tester.fillRow(1, fee: '2'),
      'notu yazılan': (tester) => tester.enter(note, 'a'),
    };
    for (final MapEntry(key: name, value: change) in changes.entries) {
      testWidgets('yalnız $name form onay ister', (tester) async {
        app = await openNewAd(tester);
        await change(tester);
        await tester.pumpAndSettle();
        await app.back(tester);
        expect(find.text(exitQuestion), findsOneWidget);
        expect(find.text('Yazdığın bilgiler silinir.'), findsOneWidget);
        app.fakeApi.reply(200, playerBookingJson());
        await tester.submit('Kaydetmeden çık');
        expect(app.location, '/bookings/40');
      });
    }

    testWidgets('istek sürerken geri, satır silme ve ikinci basış çalışmaz', (tester) async {
      app = await openNewAd(tester);
      await fillFirst(tester);
      await tester.addRow();
      await tester.fillRow(2, position: 'Kaleci', count: '1', fee: '10');
      final held = app.fakeApi.hold();
      await tester.publish(settle: false);
      await tester.pump();
      expect(tester.isBusy(publishAd), isTrue);
      await tester.binding.handlePopRoute();
      await tester.tapAt(tester.getCenter(find.bySemanticsLabel('2. satır, sil')));
      await tester.tapAt(tester.getCenter(tester.button(publishAd)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(app.location, '/bookings/40/new-ad');
      expect(find.text(exitQuestion), findsNothing);
      expect(tester.rowTitles, hasLength(2));
      expect(app.fakeApi.sent, [posted]);
      held.reply(201, adJson);
      await tester.pumpAndSettle();
      expect(app.location, '/ads/9');
    });

    testWidgets('rezervasyon bilgisi yoksa Rezervasyonlarım açılır', (tester) async {
      app = await startAds(tester);
      app.fakeApi.reply(200, pageJson([]));
      await app.go(tester, AppRoutes.newAd(40));
      expect(app.location, AppRoutes.bookings);
    });
  });
}
