import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/widgets/app_badge.dart';
import 'package:sahabul/widgets/business/business_card.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/info_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/error_view.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/business_json.dart';
import '../../support/complaint_screens.dart' show complaintsCountPath;
import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _path = '/api/admin/businesses';
const _calendarButton = 'Takvimi aç';

void main() {
  late TestApp app;

  /// Yalnız İşletmeler gerçek ekrandır. [pending] ilk yüklenen Bekleyen sekmesidir.
  Future<void> open(
    WidgetTester tester, {
    List<Map<String, dynamic>>? pending,
    int badge = 0,
    Size size = const Size(360, 740),
  }) async {
    setScreen(tester, size);
    Countdown.now = () => DateTime.utc(2026, 12, 26, 9);
    addTearDown(() => Countdown.now = DateTime.now);
    app = TestApp(
      screens: {AppRoutes.businesses: screenBuilders[AppRoutes.businesses]!},
      badges: badgeSources,
    );
    app.fakeApi
      ..when('GET', '$_path/pending-count', 200, {'count': badge})
      ..when('GET', complaintsCountPath, 200, {'count': 0});
    await app.pump(tester);
    app.fakeApi.reply(200, pageJson(pending ?? [businessSummaryJson(1), businessSummaryJson(2)]));
    await app.logIn(tester, Visitor.admin);
  }

  /// Rozet dışındaki istekler.
  List<FakeRequest> requests() => [
    for (final request in app.fakeApi.requests)
      if (!request.path.endsWith('pending-count')) request,
  ];

  int badgeRequests() => [
    for (final request in app.fakeApi.requests)
      if (request.path == '$_path/pending-count') request,
  ].length;

  Future<void> selectTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(AppTabs), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  Future<void> openTab(
    WidgetTester tester,
    String label,
    List<Map<String, dynamic>> items, {
    bool hasNext = false,
    int? totalItems,
  }) async {
    app.fakeApi.reply(200, pageJson(items, hasNext: hasNext, totalItems: totalItems));
    await selectTab(tester, label);
  }

  /// [id]'nin kartına dokunur; [detail] pencerenin cevabıdır.
  Future<void> openSheet(WidgetTester tester, int id, Map<String, dynamic> detail) async {
    app.fakeApi.when('GET', '$_path/$id', 200, detail);
    await tester.tap(find.widgetWithText(BusinessCard, 'İşletme $id'));
    await tester.pumpAndSettle();
  }

  Future<void> tapLast(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(SheetFrame), matching: find.text(text));

  List<String> cardNames(WidgetTester tester) => [
    for (final card in tester.widgetList<BusinessCard>(find.byType(BusinessCard))) card.name,
  ];

  List<(String, String)> infoOf(WidgetTester tester) => [
    for (final card in tester.widgetList<InfoCard>(find.byType(InfoCard)))
      for (final item in card.items) (item.label, item.value),
  ];

  group('FR-69: sekmeler ve kartlar', () {
    testWidgets('Bekleyen seçili gelir; kartta sahip ve başvuru tarihi yazar', (tester) async {
      await open(
        tester,
        pending: [
          businessSummaryJson(1),
          // Türkiye'de 1 Ocak 2026.
          businessSummaryJson(2, {'submittedAt': '2025-12-31T22:00:00Z'}),
        ],
      );
      expect(requests().single.query, {'status': 'PENDING', 'page': 0, 'size': 20});
      final [first, second] = tester.widgetList<BusinessCard>(find.byType(BusinessCard)).toList();
      expect(first.name, 'İşletme 1');
      expect(first.place, 'Kadıköy, İstanbul');
      expect(first.detail, 'Örnek Sahip · 22 Aralık');
      expect(second.detail, 'Örnek Sahip · 1 Ocak');
      expect(first.tag, isNull);
      expect(find.byType(SearchField), findsNothing);
    });

    testWidgets('FR-65: tablette arama alanı ortadaki 600 genişliktedir', (tester) async {
      await open(tester, size: const Size(1280, 800));
      await openTab(tester, 'Onaylı', [businessSummaryJson(3)]);

      final search = tester.getRect(find.byType(SearchField));
      expect((search.left, search.right), (340 + 18, 940 - 18));
    });

    testWidgets('Onaylı kartında saha sayısı ve askıdaki sahip görünür', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', [
        businessSummaryJson(3, {'decidedAt': '2026-09-12T09:00:00Z'}),
        businessSummaryJson(4, {
          'decidedAt': '2026-09-12T09:00:00Z',
          'pitchCount': 0,
          'ownerSuspended': true,
        }),
      ]);
      expect(requests().last.query, {'status': 'APPROVED', 'page': 0, 'size': 20});
      final [first, second] = tester.widgetList<BusinessCard>(find.byType(BusinessCard)).toList();
      expect(first.detail, 'Örnek Sahip · 4 saha');
      expect(first.tag, isNull);
      expect(second.detail, 'Örnek Sahip · Henüz saha yok');
      final tag = second.tag! as StatusTag;
      expect((tag.text, tag.tone), ('Sahibi askıda', StatusTone.negative));
    });

    testWidgets('Reddedilen kartında ret tarihi ve etiketi görünür', (tester) async {
      await open(tester);
      await openTab(tester, 'Reddedilen', [
        businessSummaryJson(5, {'decidedAt': '2025-12-23T09:00:00Z'}),
      ]);
      expect(requests().last.query, {'status': 'REJECTED', 'page': 0, 'size': 20});
      final card = tester.widget<BusinessCard>(find.byType(BusinessCard));
      expect(card.detail, 'Örnek Sahip · 23 Aralık 2025');
      final tag = card.tag! as StatusTag;
      expect((tag.text, tag.tone), ('Reddedildi', StatusTone.negative));
    });

    testWidgets('kartların arası 10, üstteki parçalarla arası docs/05\'teki gibidir', (
      tester,
    ) async {
      await open(tester);
      final tabs = tester.getRect(find.byType(AppTabs));
      final [first, second] = [
        for (final element in find.byType(BusinessCard).evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ];
      expect(first.top - tabs.bottom, 16);
      expect(second.top - first.bottom, 10);

      await openTab(tester, 'Onaylı', [businessSummaryJson(3)]);
      final search = tester.getRect(find.byType(SearchField));
      expect(search.top - tabs.bottom, 16);
      expect(tester.getRect(find.byType(BusinessCard)).top - search.bottom, 10);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken dört kart iskeleti durur, sekmeler yerinde kalır', (tester) async {
      await open(tester);
      final held = app.fakeApi.hold();
      await tester.tap(find.text('Onaylı'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      expect(find.byType(AppTabs), findsOneWidget);
      expect(find.byType(SearchField), findsOneWidget);
      held.reply(200, pageJson([]));
      await tester.pumpAndSettle();
    });

    testWidgets('boş sekmelerin yazıları', (tester) async {
      await open(tester, pending: []);
      expect(find.text('Bekleyen başvuru yok'), findsOneWidget);
      expect(find.text('Yeni başvurular burada görünür.'), findsOneWidget);
      await openTab(tester, 'Onaylı', []);
      expect(find.text('Henüz onaylı işletme yok'), findsOneWidget);
      expect(find.text('Onayladığın işletmeler burada görünür.'), findsOneWidget);
      await openTab(tester, 'Reddedilen', []);
      expect(find.text('Reddedilen başvuru yok'), findsOneWidget);
      expect(find.text('Reddettiğin başvurular burada görünür.'), findsOneWidget);
    });

    testWidgets('bağlantı yoksa "Yeniden dene" sekmeyi yükler', (tester) async {
      await open(tester);
      app.fakeApi.offline();
      await selectTab(tester, 'Reddedilen');
      expect(find.byType(ErrorView), findsOneWidget);

      app.fakeApi.reply(
        200,
        pageJson([
          businessSummaryJson(5, {'decidedAt': '2026-12-23T09:00:00Z'}),
        ]),
      );
      await tester.submit('Yeniden dene');
      expect(cardNames(tester), ['İşletme 5']);
      expect(requests().last.query['status'], 'REJECTED');
    });
  });

  group('FR-69: sayfalar ve kaydırma', () {
    List<Map<String, dynamic>> items(int from, int count) => [
      for (var id = from; id < from + count; id++) businessSummaryJson(id),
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

    testWidgets('ikinci sayfa kaydırınca gelir', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', items(10, 20), hasNext: true, totalItems: 21);
      app.fakeApi.reply(200, pageJson(items(30, 1), page: 1, totalItems: 21));
      await scroll(tester, 5000);
      await scroll(tester, 500);
      expect(requests().last.query, {'status': 'APPROVED', 'page': 1, 'size': 20});
      expect(find.text('İşletme 30'), findsOneWidget);
    });

    testWidgets('sekme değişip dönünce kaydırma yeri kalır, arka planda yenilenir', (tester) async {
      await open(tester, pending: items(1, 12));
      await scroll(tester, 300);
      final scrolled = offset(tester);
      expect(scrolled, greaterThan(200));
      await openTab(tester, 'Reddedilen', []);

      final held = app.fakeApi.hold();
      await selectTab(tester, 'Bekleyen');
      expect(find.byType(SkeletonCard), findsNothing);
      held.reply(200, pageJson(items(1, 12)));
      await tester.pumpAndSettle();
      expect(offset(tester), scrolled);
      expect(requests(), hasLength(3));
    });

    testWidgets('arama değişince liste en üstten başlar', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', items(10, 12));
      await scroll(tester, 300);
      app.fakeApi.reply(200, pageJson(items(10, 12)));
      await tester.enterText(find.byType(EditableText), 'işletme');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(offset(tester), 0);
    });

    testWidgets('ekrana dönünce yalnız açık sekme yenilenir', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', items(10, 2));
      await app.go(tester, AppRoutes.users);
      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson(items(10, 3)));
      await app.go(tester, AppRoutes.businesses);
      expect(requests().single.query['status'], 'APPROVED');
      expect(cardNames(tester), hasLength(3));
    });
  });

  group('FR-75: arama', () {
    Future<void> type(WidgetTester tester, String text, {int wait = 400}) async {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump(Duration(milliseconds: wait));
    }

    testWidgets('yazma bitince tek istek gider, bulunan sayısı yazar', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', [businessSummaryJson(3)]);
      expect(tester.widget<SearchField>(find.byType(SearchField)).hint, 'İşletme adı');
      expect(find.textContaining('işletme bulundu'), findsNothing);
      app.fakeApi.requests.clear();

      await type(tester, 'mer', wait: 300);
      await type(tester, 'merkez ', wait: 399);
      expect(requests(), isEmpty);
      app.fakeApi.reply(
        200,
        pageJson([businessSummaryJson(3), businessSummaryJson(4)], totalItems: 1204),
      );
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(requests().single.query, {
        'status': 'APPROVED',
        'search': 'merkez',
        'page': 0,
        'size': 20,
      });
      expect(find.text('1.204 işletme bulundu'), findsOneWidget);
    });

    testWidgets('boşluk eklemek istek göndermez, silmek bütün listeyi getirir', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', [businessSummaryJson(3)]);
      app.fakeApi.requests.clear();
      await type(tester, '   ');
      expect(requests(), isEmpty);

      app.fakeApi.reply(200, pageJson([businessSummaryJson(3)]));
      await type(tester, 'mer');
      await tester.pumpAndSettle();
      await type(tester, 'mer ');
      await tester.pumpAndSettle();
      expect(requests(), hasLength(1));

      app.fakeApi.reply(200, pageJson([businessSummaryJson(3)]));
      await type(tester, '');
      await tester.pumpAndSettle();
      expect(requests().last.query.containsKey('search'), isFalse);
      expect(find.textContaining('işletme bulundu'), findsNothing);
    });

    testWidgets('sonuç yoksa arama alanı kalır, sekme değişince arama metni silinmez', (
      tester,
    ) async {
      await open(tester);
      await openTab(tester, 'Onaylı', [businessSummaryJson(3)]);
      app.fakeApi.reply(200, pageJson([]));
      await type(tester, 'yok');
      await tester.pumpAndSettle();
      expect(find.text('İşletme bulunamadı'), findsOneWidget);
      expect(find.text('Adı kontrol edip yeniden ara.'), findsOneWidget);
      expect(find.byType(SearchField), findsOneWidget);
      expect(find.textContaining('işletme bulundu'), findsNothing);

      await openTab(tester, 'Reddedilen', []);
      expect(find.text('Reddedilen başvuru yok'), findsOneWidget);
      await openTab(tester, 'Onaylı', []);
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'yok');
      expect(requests().last.query['search'], 'yok');
    });
  });

  testWidgets('klavye, liste kaydırılınca ve pencere açılınca kapanır', (tester) async {
    await open(tester);
    await openTab(tester, 'Onaylı', [for (var id = 10; id < 22; id++) businessSummaryJson(id)]);
    bool focused() =>
        tester.state<EditableTextState>(find.byType(EditableText)).widget.focusNode.hasFocus;

    await tester.tap(find.byType(SearchField));
    await tester.pumpAndSettle();
    expect(focused(), isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, -50));
    await tester.pumpAndSettle();
    expect(focused(), isFalse);

    await tester.tap(find.byType(SearchField));
    await tester.pumpAndSettle();
    await openSheet(tester, 11, businessDetailJson(11, 'APPROVED'));
    await app.back(tester);
    expect(focused(), isFalse);
  });

  group('FR-69: işletme penceresi', () {
    testWidgets('cevap gelmeden başlığıyla açılır; bağlantı yoksa yeniden denenir', (tester) async {
      await open(tester);
      final held = app.fakeApi.hold();
      await tester.tap(find.text('İşletme 1'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(inSheet('İşletme 1'), findsOneWidget);
      expect(find.byType(SmallSpinner), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);

      held.offline();
      await tester.pumpAndSettle();
      expect(find.textContaining('Bağlantı kurulamadı.', findRichText: true), findsOneWidget);
      app.fakeApi.reply(200, businessDetailJson(1, 'PENDING'));
      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(find.text('Onayla'), findsOneWidget);
    });

    testWidgets('bekleyen: başvuru bilgileri ve iki düğme', (tester) async {
      await open(tester);
      await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
      expect(find.text("22 Aralık'ta başvurdu"), findsOneWidget);
      expect(infoOf(tester), [
        ('Sahibi', 'Örnek Sahip'),
        ('Sahibin e-postası', 'sahip@example.com'),
        ('İşletme telefonu', '+90 216 000 00 00'),
        ('İl / ilçe', 'İstanbul / Kadıköy'),
        ('Açık adres', 'Örnek Mah. 1. Sok. No: 1'),
        ('Vergi numarası', '1234567890'),
      ]);
      expect(find.text('Reddet'), findsOneWidget);
      expect(find.text('Onayla'), findsOneWidget);
      app.fakeApi.requests.clear();
      await app.back(tester);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('onaylı: sahalar durumlarıyla, "Takvimi aç" takvime götürür', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', [businessSummaryJson(5)]);
      await openSheet(
        tester,
        5,
        businessDetailJson(5, 'APPROVED', {
          // Türkiye'de 12 Eylül.
          'decidedAt': '2025-09-11T22:00:00Z',
          'pitches': [
            for (final (id, status) in [
              'PUBLISHED',
              'UNPUBLISHED',
              'HOURS_MISSING',
              'PRICES_MISSING',
            ].indexed)
              {'id': id, 'name': 'Saha $id', 'status': status},
          ],
        }),
      );
      expect(find.text("12 Eylül 2025'te onaylandı"), findsOneWidget);
      expect(find.text('Sahalar (4)'), findsOneWidget);
      expect(find.text('Başvuru bilgileri'), findsOneWidget);
      expect(
        [for (final row in tester.widgetList<AppRow>(find.byType(AppRow))) row.text],
        ['Saha 0', 'Saha 1', 'Saha 2', 'Saha 3'],
      );
      expect(
        [
          for (final tag in tester.widgetList<StatusTag>(
            find.descendant(of: find.byType(AppRow), matching: find.byType(StatusTag)),
          ))
            (tag.text, tag.tone),
        ],
        [
          ('Yayında', StatusTone.positive),
          ('Yayında değil', StatusTone.neutral),
          ('Çalışma saati eksik', StatusTone.negative),
          ('Fiyat eksik', StatusTone.negative),
        ],
      );

      await tester.submit(_calendarButton);
      expect(app.location, '/businesses/5/calendar');
      app.fakeApi.reply(200, pageJson([businessSummaryJson(5)]));
      await app.back(tester);
      expect(app.location, AppRoutes.businesses);
      expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 1);
    });

    testWidgets('onaylı, sahası yok', (tester) async {
      await open(tester);
      await openTab(tester, 'Onaylı', [businessSummaryJson(5)]);
      await openSheet(tester, 5, businessDetailJson(5, 'APPROVED'));
      expect(inSheet('Sahalar'), findsOneWidget);
      expect(find.text('Henüz saha eklenmemiş.'), findsOneWidget);
      expect(tester.button(_calendarButton), findsOneWidget);
    });

    testWidgets('reddedilen: gerekçe görünür, düğme yoktur', (tester) async {
      await open(tester);
      final rejected = businessSummaryJson(5, {'decidedAt': '2026-12-23T09:00:00Z'});
      await openTab(tester, 'Reddedilen', [rejected]);
      await openSheet(tester, 5, businessDetailJson(5, 'REJECTED'));
      expect(find.text("23 Aralık'ta reddedildi"), findsOneWidget);
      expect(infoOf(tester).first, ('Ret gerekçesi', 'Açık adres eksik.'));
      expect(infoOf(tester), hasLength(7));
      for (final label in ['Reddet', 'Onayla', _calendarButton]) {
        expect(find.text(label), findsNothing);
      }
    });

    testWidgets('durum değişmişse yeni hâliyle çizilir, kapanınca liste ve rozet yenilenir', (
      tester,
    ) async {
      await open(tester);
      await openSheet(
        tester,
        1,
        businessDetailJson(1, 'APPROVED', {
          'pitches': [
            {'id': 4, 'name': 'A Sahası', 'status': 'PUBLISHED'},
          ],
        }),
      );
      expect(find.text('Sahalar (1)'), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson([businessSummaryJson(2)]));
      // Pencerenin üstündeki karartılmış yer.
      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);
      expect(cardNames(tester), ['İşletme 2']);
      expect(badgeRequests(), 1);
    });

    testWidgets('yeniden gönderilmiş başvuruya Reddedilen\'den karar verilir', (tester) async {
      await open(tester);
      final rejected = businessSummaryJson(5, {'decidedAt': '2026-12-23T09:00:00Z'});
      await openTab(tester, 'Reddedilen', [rejected]);
      await openSheet(tester, 5, businessDetailJson(5, 'PENDING'));
      await tapLast(tester, 'Onayla');

      // Vazgeçilse de eski kart kalmaz.
      app.fakeApi.reply(200, pageJson([rejected]));
      app.fakeApi.requests.clear();
      await tapLast(tester, 'Vazgeç');
      expect('${requests().single}', 'GET $_path');

      await openSheet(tester, 5, businessDetailJson(5, 'PENDING'));
      await tapLast(tester, 'Onayla');
      app.fakeApi
        ..requests.clear()
        ..reply(204)
        ..reply(200, pageJson([]));
      await tester.submit('Onayla');
      expect(
        [for (final request in requests()) '$request'],
        ['POST $_path/5/approve', 'GET $_path'],
      );
      expect(stripText('İşletme 5 onaylandı.'), findsOneWidget);
    });
  });

  group('FR-12, 69: karar', () {
    testWidgets('onaylayınca kart listeyi beklemeden kalkar, şerit çıkar, rozet yenilenir', (
      tester,
    ) async {
      await open(tester, badge: 2);
      await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
      await tapLast(tester, 'Onayla');
      expect(find.text('İşletme 1 onaylansın mı?'), findsOneWidget);
      expect(
        find.text(
          'Sahibi saha ekleyip rezervasyon almaya başlayabilir. Onay geri alınamaz.',
          findRichText: true,
        ),
        findsOneWidget,
      );

      expect(tester.widget<PrimaryButton>(find.byType(PrimaryButton)).danger, isFalse);

      app.fakeApi
        ..requests.clear()
        ..when('GET', '$_path/pending-count', 200, {'count': 1})
        ..reply(204);
      final list = app.fakeApi.hold();
      await tester.submit('Onayla');
      expect('${requests().first}', 'POST $_path/1/approve');
      expect(cardNames(tester), ['İşletme 2']);
      expect(stripText('İşletme 1 onaylandı.'), findsOneWidget);
      expect(find.widgetWithText(AppBadge, '1'), findsOneWidget);

      list.offline();
      await tester.pumpAndSettle();
      expect(cardNames(tester), ['İşletme 2']);
    });

    testWidgets('boş gerekçe gönderilmez; gerekçe boşlukları atılıp gider', (tester) async {
      await open(tester, pending: [businessSummaryJson(1)]);
      await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
      await tapLast(tester, 'Reddet');
      expect(find.text('Başvuruyu reddet'), findsOneWidget);
      expect(find.text('Neyi düzeltmesi gerekiyor?'), findsOneWidget);
      expect(find.text('0/500'), findsOneWidget);
      expect(
        find.text(
          'Gerekçeyi işletme sahibi görür. Başvurusunu düzeltip yeniden gönderebilir.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      app.fakeApi.requests.clear();

      await tester.enter('Gerekçe', '  ');
      await tester.submit('Reddet');
      expect(tester.errorOf('Gerekçe'), 'Gerekçeyi yaz.');
      expect(app.fakeApi.requests, isEmpty);

      await tester.enter('Gerekçe', ' Adres eksik. ');
      await tester.pump();
      expect(tester.errorOf('Gerekçe'), isNull);
      app.fakeApi
        ..reply(204)
        ..reply(200, pageJson([]));
      await tester.submit('Reddet');
      expect('${requests().first}', 'POST $_path/1/reject');
      expect(requests().first.body, {'reason': 'Adres eksik.'});
      expect(stripText('İşletme 1 reddedildi.'), findsOneWidget);
      expect(find.text('Bekleyen başvuru yok'), findsOneWidget);
    });

    testWidgets('backend\'in gerekçe hatası alanda yazar, pencere açık kalır', (tester) async {
      await open(tester);
      await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
      await tapLast(tester, 'Reddet');
      await tester.enter('Gerekçe', 'Eksik');
      app.fakeApi.error('VALIDATION_FAILED', status: 400, fields: {'reason': 'Gerekçe uygunsuz.'});
      await tester.submit('Reddet');
      expect(tester.errorOf('Gerekçe'), 'Gerekçe uygunsuz.');
      expect(find.text('Bir sorun oluştu. Yeniden dene.'), findsNothing);
    });

    testWidgets('bağlantı yoksa pencerede yazar, gerekçe silinmez', (tester) async {
      await open(tester);
      await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
      await tapLast(tester, 'Reddet');
      await tester.enter('Gerekçe', 'Eksik');
      app.fakeApi.offline();
      await tester.submit('Reddet');
      expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
      expect(tester.textOf('Gerekçe'), 'Eksik');
      expect(cardNames(tester), hasLength(2));
    });

    for (final (button, action) in [('Onayla', 'approve'), ('Reddet', 'reject')]) {
      testWidgets('$button: başkası önce sonuçlandırdıysa pencere kapanır, liste yenilenir', (
        tester,
      ) async {
        await open(tester);
        await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
        await tapLast(tester, button);
        if (action == 'reject') await tester.enter('Gerekçe', 'Eksik');
        app.fakeApi
          ..requests.clear()
          ..error('APPLICATION_ALREADY_DECIDED', status: 409)
          ..reply(200, pageJson([businessSummaryJson(2)]));
        await tester.submit(button);

        expect(
          [for (final request in requests()) '$request'],
          ['POST $_path/1/$action', 'GET $_path'],
        );
        expect(find.byType(SheetFrame), findsNothing);
        expect(stripText('Bu başvuru zaten sonuçlanmış.'), findsOneWidget);
        expect(cardNames(tester), ['İşletme 2']);
        expect(badgeRequests(), 1);
      });
    }

    testWidgets('"Vazgeç" istek göndermeden listeye döner', (tester) async {
      await open(tester);
      await openSheet(tester, 1, businessDetailJson(1, 'PENDING'));
      await tapLast(tester, 'Onayla');
      app.fakeApi.requests.clear();
      await tapLast(tester, 'Vazgeç');
      expect(find.byType(SheetFrame), findsNothing);
      expect(app.fakeApi.requests, isEmpty);
      expect(cardNames(tester), hasLength(2));
    });
  });

  testWidgets('FR-10: oyuncu İşletmeler\'i açamaz', (tester) async {
    app = TestApp(screens: screensWithoutHomes);
    await app.pump(tester);
    await app.logIn(tester, Visitor.player);
    await app.go(tester, AppRoutes.businesses);
    expect(app.location, AppRoutes.pitches);
    expect(app.fakeApi.requests, isEmpty);
  });
}
