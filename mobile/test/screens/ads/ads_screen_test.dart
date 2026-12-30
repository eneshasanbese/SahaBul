import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/join_request_card.dart';
import 'package:sahabul/widgets/cards/player_ad_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/fields/filter_row.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

const _firstPage = {'page': 0, 'size': 20};

void main() {
  late TestApp app;

  Future<void> openTab(WidgetTester tester, String label, List<Map<String, dynamic>> items) async {
    app.fakeApi.reply(200, pageJson(items));
    await tester.selectTab(label);
  }

  List<String> texts(WidgetTester tester, Finder card) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: card, matching: find.byType(Text)),
    ))
      text.data ?? text.textSpan!.toPlainText(),
  ];

  List<String> names(WidgetTester tester) => [
    for (final card in tester.widgetList<PlayerAdCard>(find.byType(PlayerAdCard)))
      card.businessName,
  ];

  String note(WidgetTester tester) => tester.widget<FilterRow>(find.byType(FilterRow)).note;

  StatusView empty(WidgetTester tester) => tester.widget<StatusView>(find.byType(StatusView));

  group('FR-73: listeler', () {
    testWidgets('Tüm ilanlar: dolu, ücretsiz ve kuruşlu satır; durum ve istek sayısı yoktur', (
      tester,
    ) async {
      app = await openAds(
        tester,
        totalItems: 1204,
        ads: [
          // Türkiye'de 1 Ocak cuma 00:00.
          adCardJson(9, {
            'startsAt': '2026-12-31T21:00:00Z',
            'positions': [
              adPositionJson({'position': 'GOALKEEPER', 'level': 'INTERMEDIATE', 'openCount': 0}),
              adPositionJson({'position': 'ANY', 'level': 'BEGINNER', 'feePerPerson': 0}),
              adPositionJson({'openCount': 1, 'feePerPerson': 1250.5}),
            ],
          }),
        ],
      );
      expect(app.fakeApi.sent, ['GET $adsPath']);
      expect(app.fakeApi.requests.last.query, _firstPage);
      expect(texts(tester, find.byType(PlayerAdCard)), [
        'Oca', '1', 'Cum', 'İşletme 9', 'A Sahası · Kadıköy', '00:00–01:00', //
        'Kaleci · Orta', 'Doldu', //
        'Fark etmez · Başlangıç', '2 yer · Ücretsiz', //
        'Forvet · İyi', '1 yer · 1.250,50 TL',
      ]);
      expect(tester.tags, isEmpty);
      expect(note(tester), '1.204 açık ilan');

      await tester.tap(find.byType(PlayerAdCard));
      await tester.pumpAndSettle();
      expect(app.location, '/ads/9');
    });

    testWidgets('İlanlarım: üç durum, bekleyen istek sayısı; 0 yazmaz, filtre satırı yoktur', (
      tester,
    ) async {
      app = await openAds(tester);
      await openTab(tester, 'İlanlarım', [
        adCardJson(1, {'pendingRequestCount': 3}),
        adCardJson(2, {'status': 'FULL', 'pendingRequestCount': 0}),
        adCardJson(3, {'status': 'CLOSED', 'pendingRequestCount': 0}),
      ]);
      expect(app.fakeApi.sent, ['GET $adsPath', 'GET $myAdsPath']);
      expect(app.fakeApi.requests.last.query, _firstPage);
      expect(tester.tags, [
        ('Açık', StatusTone.positive),
        ('Doldu', StatusTone.neutral),
        ('Kapandı', StatusTone.neutral),
      ]);
      expect(find.text('3 istek'), findsOneWidget);
      expect(find.textContaining('istek'), findsOneWidget);
      expect(find.byType(FilterRow), findsNothing);
    });

    testWidgets('FR-54, FR-55: İsteklerim\'de sekiz etiket; kart ilanı açar', (tester) async {
      app = await openAds(tester);
      const statuses = [
        ('PENDING', false),
        ('ACCEPTED', false),
        ('ACCEPTED', true),
        ('REJECTED', false),
        ('REMOVED', false),
        ('WITHDRAWN', false),
        ('LEFT', false),
        ('DROPPED', true),
      ];
      tester.view.physicalSize = const Size(360, 1600);
      await openTab(tester, 'İsteklerim', [
        for (final (index, (status, cancelled)) in statuses.indexed)
          joinRequestJson(index + 1, {'status': status, 'matchCancelled': cancelled}),
      ]);
      expect(app.fakeApi.sent.last, 'GET $myRequestsPath');
      expect(app.fakeApi.requests.last.query, _firstPage);
      expect(tester.tags, [
        ('Cevap bekliyor', StatusTone.neutral),
        ('Kabul edildi', StatusTone.positive),
        ('Maç iptal edildi', StatusTone.negative),
        ('Reddedildi', StatusTone.negative),
        ('Çıkarıldın', StatusTone.negative),
        ('Geri çektin', StatusTone.neutral),
        ('Vazgeçtin', StatusTone.neutral),
        ('Sona erdi', StatusTone.neutral),
      ]);
      final first = find.byType(JoinRequestCard).first;
      expect(texts(tester, first).skip(3), [
        'İşletme 1', 'A Sahası · Kadıköy', '20:00–21:00', //
        'İsteğin: Forvet · İyi', 'Cevap bekliyor',
      ]);
      expect(find.byType(FilterRow), findsNothing);

      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(app.location, '/ads/101');
    });

    testWidgets('ayrıntıdan dönünce yalnız açık sekme yenilenir, kaydırma yeri kalır', (
      tester,
    ) async {
      app = await openAds(tester);
      await openTab(tester, 'İlanlarım', adCards(1, 12));
      await tester.scrollList(300);
      final scrolled = tester.scrolled;
      expect(scrolled, greaterThan(200));
      await tester.tap(find.byType(PlayerAdCard).hitTestable().first);
      await tester.pumpAndSettle();

      app.fakeApi.requests.clear();
      final held = app.fakeApi.hold();
      await app.back(tester);
      expect(find.byType(SkeletonCard), findsNothing);
      expect(tester.scrolled, scrolled);
      held.reply(200, pageJson(adCards(1, 12)));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, ['GET $myAdsPath']);
      expect(tester.scrolled, scrolled);
    });

    testWidgets('sekmeye dönünce iskelet çıkmaz, liste yenilenir', (tester) async {
      app = await openAds(tester);
      await openTab(tester, 'İlanlarım', []);
      final held = app.fakeApi.hold();
      await tester.selectTab('Tüm ilanlar');
      expect(names(tester), ['İşletme 1', 'İşletme 2']);
      held.reply(200, pageJson([adCardJson(2)]));
      await tester.pumpAndSettle();
      expect(names(tester), ['İşletme 2']);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('21. ilan ikinci sayfadan tekrarsız gelir', (tester) async {
      app = await openAds(tester, ads: adCards(1, 20), hasNext: true);
      app.fakeApi.reply(200, pageJson(adCards(20, 2), page: 1, totalItems: 21));
      await tester.scrollList(6000);
      await tester.scrollList(1000);
      expect(app.fakeApi.requests.last.query, {'page': 1, 'size': 20});
      expect(find.text('İşletme 20'), findsOneWidget);
      expect(find.text('İşletme 21'), findsOneWidget);
    });

    testWidgets('yüklenirken ve hatada filtre satırı yerinde, sayısız durur', (tester) async {
      app = await startAds(tester);
      final held = app.fakeApi.hold();
      app.router.router.go(AppRoutes.ads);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(SkeletonCard), findsNWidgets(3));
      expect(note(tester), isEmpty);

      held.offline();
      await tester.pumpAndSettle();
      expect(empty(tester).title, 'Bağlantı kurulamadı');
      expect(note(tester), isEmpty);

      app.fakeApi.reply(500);
      await tester.submit('Yeniden dene');
      expect(empty(tester).title, 'Bir sorun oluştu');
      app.fakeApi.reply(200, pageJson([adCardJson(1)]));
      await tester.submit('Yeniden dene');
      expect(note(tester), '1 açık ilan');
    });

    testWidgets('her sekmenin boş yazısı kendisinindir', (tester) async {
      app = await openAds(tester, ads: []);
      expect(empty(tester).title, 'Şu an açık ilan yok');
      expect(find.text('Yeni ilanlar açıldıkça burada görünür.'), findsOneWidget);
      expect(note(tester), isEmpty);

      await openTab(tester, 'İlanlarım', []);
      expect(empty(tester).title, 'Henüz ilan açmadın');
      expect(
        find.text('Kesinleşmiş bir rezervasyonun ayrıntısından oyuncu arayabilirsin.'),
        findsOneWidget,
      );
      await openTab(tester, 'İsteklerim', []);
      expect(empty(tester).title, 'Henüz istek göndermedin');
      expect(find.text("Tüm ilanlar'dan bir maça katılma isteği gönderebilirsin."), findsOneWidget);
    });
  });

  group('FR-50: filtre', () {
    /// Filtreyi uygular; [ads] yeni listedir.
    Future<void> show(WidgetTester tester, List<Map<String, dynamic>> ads) async {
      app.fakeApi.reply(200, pageJson(ads));
      await tester.submit(showAds);
    }

    Future<void> removeChip(
      WidgetTester tester,
      String text,
      List<Map<String, dynamic>> ads,
    ) async {
      app.fakeApi.reply(200, pageJson(ads));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('il seçmeden tarihle aranır', (tester) async {
      app = await openAds(tester);
      await tester.openFilter();
      expect(tester.isEnabled('İlçe'), isFalse);
      await tester.select('Tarih', 'Paz 27 Aralık');
      await show(tester, [adCardJson(3)]);
      expect(app.fakeApi.requests.last.query, {'date': '2026-12-27', ..._firstPage});
      expect(tester.chips, ['Paz 27 Ara']);
      expect(note(tester), '1 ilan bulundu');
    });

    testWidgets('dört filtre istekte, etiketlerde ve düğmede görünür; etiketle kalkar', (
      tester,
    ) async {
      app = await openAds(tester);
      await tester.openFilter();
      await tester.select('İl', 'İstanbul');
      await tester.select('İlçe', 'Kadıköy');
      await tester.select('Tarih', 'Cmt 26 Aralık');
      await tester.openField('Mevki');
      expect(tester.options, ['Kaleci', 'Defans', 'Orta saha', 'Forvet']);
      await tester.choose('Forvet');
      await tester.openField('Seviye');
      expect(tester.options, ['Başlangıç', 'Orta', 'İyi']);
      await tester.choose('İyi');
      await show(tester, [adCardJson(3)]);
      expect(app.fakeApi.requests.last.query, {
        'provinceId': 34,
        'districtId': 444,
        'date': '2026-12-26',
        'position': 'FORWARD',
        'level': 'ADVANCED',
        ..._firstPage,
      });
      expect(tester.chips, ['İstanbul, Kadıköy', 'Cmt 26 Ara', 'Forvet', 'İyi']);
      expect(tester.filterCount, 4);

      await removeChip(tester, 'İstanbul, Kadıköy', []);
      expect(tester.chips, ['Cmt 26 Ara', 'Forvet', 'İyi']);
      expect(app.fakeApi.requests.last.query, {
        'date': '2026-12-26',
        'position': 'FORWARD',
        'level': 'ADVANCED',
        ..._firstPage,
      });
      expect(note(tester), isEmpty);
      expect(empty(tester).title, 'Uygun ilan bulunamadı');
      expect(find.text('Filtreleri değiştirip yeniden dene.'), findsOneWidget);
    });

    testWidgets('filtre değişince liste en üstten başlar', (tester) async {
      app = await openAds(tester, ads: adCards(1, 12));
      await tester.scrollList(500);
      expect(tester.scrolled, greaterThan(300));
      await tester.openFilter();
      await tester.select('Seviye', 'Orta');
      await show(tester, adCards(1, 12));
      expect(tester.scrolled, 0);
    });

    testWidgets('pencere kapatılınca filtre değişmez; "Temizle" yalnız penceredekini siler', (
      tester,
    ) async {
      app = await openAds(tester);
      await tester.openFilter();
      await tester.select('İl', 'İstanbul');
      await tester.select('İlçe', 'Kadıköy');
      await tester.select('Tarih', 'Cmt 26 Aralık');
      await tester.select('Mevki', 'Kaleci');
      await tester.select('Seviye', 'Orta');
      await show(tester, [adCardJson(3)]);
      app.fakeApi.requests.clear();

      const fields = ['İl', 'İlçe', 'Tarih', 'Mevki', 'Seviye'];
      List<String?> values() => [for (final label in fields) tester.valueOf(label)];
      await tester.openFilter();
      expect(values(), ['İstanbul', 'Kadıköy', 'Cmt 26 Aralık', 'Kaleci', 'Orta']);
      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();
      expect(values(), [null, null, null, null, null]);
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, isEmpty);
      expect(tester.filterCount, 4);

      await tester.openFilter();
      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();
      await show(tester, [adCardJson(3)]);
      expect(app.fakeApi.requests.last.query, _firstPage);
      expect(note(tester), '1 açık ilan');
    });

    testWidgets('il değişince ilçe boşalır, "Bütün ilçeler" ilçeyi kaldırır', (tester) async {
      app = await openAds(tester);
      await tester.openFilter();
      await tester.select('İl', 'İstanbul');
      await tester.select('İlçe', 'Kadıköy');
      await tester.select('İl', 'İstanbul');
      expect(tester.valueOf('İlçe'), 'Kadıköy');
      await tester.select('İl', 'Adana');
      expect(tester.valueOf('İlçe'), isNull);

      await tester.select('İl', 'İstanbul');
      await tester.select('İlçe', 'Kadıköy');
      await tester.select('İlçe', 'Bütün ilçeler');
      expect(tester.valueOf('İlçe'), isNull);
    });

    testWidgets('günü geçen tarihin etiketi kalır, pencerede boşalır', (tester) async {
      app = await openAds(tester);
      await tester.openFilter();
      await tester.select('Tarih', 'Cmt 26 Aralık');
      await show(tester, [adCardJson(3)]);
      setTime(23, 30);
      expect(tester.chips, ['Cmt 26 Ara']);
      await tester.openFilter();
      expect(tester.valueOf('Tarih'), isNull);
    });
  });
}
