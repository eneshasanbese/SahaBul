import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/cards/stars.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/review_json.dart';
import '../../support/test_app.dart';

void main() {
  late TestApp app;

  /// Rezervasyonlarım'ı açar; [upcoming] ilk yüklenen Gelecek sekmesidir.
  Future<void> open(
    WidgetTester tester, {
    List<Map<String, dynamic>>? upcoming,
    bool hasNext = false,
  }) async {
    app = await startBookings(tester, size: const Size(360, 740));
    app.fakeApi.reply(
      200,
      pageJson(upcoming ?? [bookingCardJson(40), bookingCardJson(41)], hasNext: hasNext),
    );
    await app.go(tester, AppRoutes.bookings);
  }

  Future<void> selectTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(AppTabs), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label, List<Map<String, dynamic>> items) async {
    app.fakeApi.reply(200, pageJson(items));
    await selectTab(tester, label);
  }

  List<String> names(WidgetTester tester) => [
    for (final card in tester.widgetList<BookingCard>(find.byType(BookingCard))) card.businessName,
  ];

  List<Map<String, dynamic>> items(int from, int count) => [
    for (var id = from; id < from + count; id++) bookingCardJson(id),
  ];

  Future<void> scroll(WidgetTester tester, double distance) async {
    await tester.drag(find.byType(ListView), Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  double offset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)),
      )
      .position
      .pixels;

  group('FR-31: sekmeler ve kartlar', () {
    testWidgets('kartta tarih, saha, ilçe, saat ve tutar yazar; dokununca ayrıntı açılır', (
      tester,
    ) async {
      await open(
        tester,
        upcoming: [
          // Türkiye'de 1 Ocak cuma 00:00.
          bookingCardJson(40, {'startsAt': '2026-12-31T21:00:00Z', 'price': 1250.5}),
        ],
      );
      expect(app.fakeApi.requests.single.path, bookingsPath);
      expect(app.fakeApi.requests.single.query, {'tab': 'UPCOMING', 'page': 0, 'size': 20});
      expect(
        [
          for (final text in tester.widgetList<Text>(
            find.descendant(of: find.byType(BookingCard), matching: find.byType(Text)),
          ))
            text.data,
        ],
        ['Oca', '1', 'Cum', 'İşletme 40', '1.250,50 TL', 'A Sahası · Kadıköy', '00:00–01:00'],
      );

      app.fakeApi.reply(200, playerBookingJson());
      await tester.tap(find.byType(BookingCard));
      await tester.pumpAndSettle();
      expect(app.location, '/bookings/40');
    });

    testWidgets('her sekme kendi listesini ister ve kendi boş yazısını gösterir', (tester) async {
      await open(tester, upcoming: []);
      expect(tester.widget<StatusView>(find.byType(StatusView)).title, 'Gelecek rezervasyonun yok');
      expect(find.text("Sahalar'dan boş bir saat seçip yerini ayırtabilirsin."), findsOneWidget);

      await openTab(tester, 'Geçmiş', []);
      expect(app.fakeApi.requests.last.query['tab'], 'PAST');
      expect(find.text('Geçmiş rezervasyonun yok'), findsOneWidget);
      expect(find.text('Oynadığın maçlar burada görünür.'), findsOneWidget);

      await openTab(tester, 'İptal edilmiş', []);
      expect(app.fakeApi.requests.last.query['tab'], 'CANCELLED');
      expect(find.text('İptal edilmiş rezervasyonun yok'), findsOneWidget);
      expect(find.text('İptal edilen rezervasyonlar ve iadeleri burada görünür.'), findsOneWidget);
    });

    testWidgets('iptal etiketinde kimin iptal ettiği yazar', (tester) async {
      await open(tester);
      expect(find.byType(StatusTag), findsNothing);
      await openTab(tester, 'İptal edilmiş', [
        for (final (index, role) in ['PLAYER', 'OWNER', 'EMPLOYEE', 'ADMIN'].indexed)
          bookingCardJson(index, {'cancelledByRole': role}),
      ]);
      expect(
        [
          for (final tag in tester.widgetList<StatusTag>(find.byType(StatusTag)))
            (tag.text, tag.tone),
        ],
        [
          ('Sen iptal ettin', StatusTone.neutral),
          ('İşletme iptal etti', StatusTone.negative),
          ('İşletme iptal etti', StatusTone.negative),
          ('Yönetici iptal etti', StatusTone.negative),
        ],
      );
    });
  });

  group('FR-45: geçmiş maçın puanı', () {
    Finder inCard(String name, Finder part) =>
        find.descendant(of: find.widgetWithText(BookingCard, name), matching: part);

    testWidgets('puan yıldızla, hak "Değerlendir" ile görünür; ikisi de yoksa sağ boştur', (
      tester,
    ) async {
      await open(tester);
      await openTab(tester, 'Geçmiş', [
        bookingCardJson(1, {'rating': 3}),
        bookingCardJson(2, {'reviewable': true}),
        bookingCardJson(3),
      ]);
      final stars = tester.widget<Stars>(inCard('İşletme 1', find.byType(Stars)));
      expect((stars.filled, stars.size), (3, 12));
      expect(inCard('İşletme 1', find.text('Değerlendir')), findsNothing);
      expect(inCard('İşletme 2', find.text('Değerlendir')), findsOneWidget);
      expect(inCard('İşletme 2', find.byType(Stars)), findsNothing);
      final empty = tester.widget<BookingCard>(find.widgetWithText(BookingCard, 'İşletme 3'));
      expect(empty.trailing, isNull);
    });

    testWidgets('"Değerlendir" yazısı ayrıntıyı açar; değerlendirip dönünce puan çıkar', (
      tester,
    ) async {
      await open(tester);
      await openTab(tester, 'Geçmiş', [
        bookingCardJson(40, {'reviewable': true}),
      ]);
      app.fakeApi.reply(200, pastBookingJson({'reviewable': true}));
      await tester.tap(find.text('Değerlendir'));
      await tester.pumpAndSettle();
      expect(app.location, '/bookings/40');

      await tester.submit('Değerlendir');
      await tester.tapStar(5);
      await tester.enter('Yorumun', 'Güzel');
      app.fakeApi.reply(
        201,
        pastBookingJson({
          'review': reviewJson(12, {'rating': 5}),
        }),
      );
      await tester.submit('Gönder');
      app.fakeApi.reply(
        200,
        pageJson([
          bookingCardJson(40, {'rating': 5}),
        ]),
      );
      await app.back(tester);
      expect(app.fakeApi.requests.last.query['tab'], 'PAST');
      expect(tester.widget<Stars>(find.byType(Stars)).filled, 5);
    });
  });

  testWidgets('FR-55: gelecek maçın açık ve dolmuş ilanı etikette yazar', (tester) async {
    await open(
      tester,
      upcoming: [
        bookingCardJson(1, {'adStatus': 'OPEN'}),
        bookingCardJson(2, {'adStatus': 'FULL'}),
        bookingCardJson(3),
      ],
    );
    expect(
      [
        for (final card in tester.widgetList<BookingCard>(find.byType(BookingCard)))
          switch (card.tag) {
            final StatusTag tag => (tag.text, tag.tone),
            _ => null,
          },
      ],
      [('İlan açık', StatusTone.positive), ('İlan doldu', StatusTone.neutral), null],
    );
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken dört kart iskeleti durur, sekmeler yerinde kalır', (tester) async {
      await open(tester);
      final held = app.fakeApi.hold();
      await tester.tap(find.text('Geçmiş'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      expect(find.byType(AppTabs), findsOneWidget);
      held.reply(200, pageJson([]));
      await tester.pumpAndSettle();
    });

    testWidgets('bağlantı ve sunucu hatası; "Yeniden dene" sekmeyi yükler', (tester) async {
      await open(tester);
      app.fakeApi.offline();
      await selectTab(tester, 'Geçmiş');
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      app.fakeApi.reply(500);
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      app.fakeApi.reply(200, pageJson([bookingCardJson(9)]));
      await tester.submit('Yeniden dene');
      expect(names(tester), ['İşletme 9']);
      expect(app.fakeApi.requests.last.query['tab'], 'PAST');
    });

    testWidgets('21. kayıt ikinci sayfadan tekrarsız gelir', (tester) async {
      await open(tester, upcoming: items(1, 20), hasNext: true);
      app.fakeApi.reply(200, pageJson(items(20, 2), page: 1, totalItems: 21));
      await scroll(tester, 5000);
      await scroll(tester, 500);
      expect(app.fakeApi.requests.last.query, {'tab': 'UPCOMING', 'page': 1, 'size': 20});
      expect(find.text('İşletme 20'), findsOneWidget);
      expect(find.text('İşletme 21'), findsOneWidget);
    });
  });

  group('sekmeye ve ekrana dönme', () {
    testWidgets('sekmeye dönünce iskelet çıkmaz, kaydırma yeri kalır, liste yenilenir', (
      tester,
    ) async {
      await open(tester, upcoming: items(1, 12));
      await scroll(tester, 300);
      final scrolled = offset(tester);
      expect(scrolled, greaterThan(200));
      await openTab(tester, 'Geçmiş', []);

      final held = app.fakeApi.hold();
      await selectTab(tester, 'Gelecek');
      expect(find.byType(SkeletonCard), findsNothing);
      expect(offset(tester), scrolled);
      held.reply(200, pageJson(items(2, 12)));
      await tester.pumpAndSettle();
      expect(app.fakeApi.requests, hasLength(3));
      expect(find.text('İşletme 13'), findsNothing);
      await scroll(tester, 2000);
      expect(find.text('İşletme 13'), findsOneWidget);
    });

    testWidgets('FR-41: iptalden dönünce kart kalkar, yalnız açık sekme yenilenir', (tester) async {
      await open(tester);
      app.fakeApi.reply(200, playerBookingJson());
      await tester.tap(find.text('İşletme 40'));
      await tester.pumpAndSettle();
      await tester.tapRow(cancelRow);
      app.fakeApi.reply(200, cancelledBookingJson(role: 'PLAYER'));
      await tester.submit(cancelButton);

      app.fakeApi
        ..requests.clear()
        ..reply(200, pageJson([bookingCardJson(41)]));
      await app.back(tester);
      expect(app.location, AppRoutes.bookings);
      expect(app.fakeApi.requests.single.query['tab'], 'UPCOMING');
      expect(names(tester), ['İşletme 41']);
    });

    testWidgets('dönüşte bağlantı yoksa eski liste kalır', (tester) async {
      await open(tester);
      app.fakeApi.reply(200, playerBookingJson());
      await tester.tap(find.text('İşletme 40'));
      await tester.pumpAndSettle();
      app.fakeApi.offline();
      await app.back(tester);
      expect(names(tester), ['İşletme 40', 'İşletme 41']);
    });
  });
}
