import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/app_photo.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/pitch/business_pitch_card.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';

import '../../support/pitch_json.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _suspendedTitle = 'İşletme sahibinin hesabı askıda';

void main() {
  late TestApp app;

  Future<void> start(WidgetTester tester, Visitor visitor) async {
    setScreen(tester, const Size(360, 1000));
    app = TestApp(screens: screenBuilders);
    await app.pump(tester);
    await app.logIn(tester, visitor);
  }

  Future<void> open(
    WidgetTester tester,
    List<Map<String, dynamic>> pitches, {
    Visitor visitor = Visitor.owner,
  }) async {
    await start(tester, visitor);
    app.fakeApi.reply(200, pitches);
    await app.go(tester, AppRoutes.myPitches);
    expect('${app.fakeApi.requests.single}', 'GET /api/business/pitches');
  }

  testWidgets('FR-15: kartta ad, tür, puan ve durum vardır; sıra backend\'inkidir', (tester) async {
    await open(tester, [
      pitchSummaryJson(9),
      pitchSummaryJson(4, {
        'name': 'B Sahası',
        'covered': false,
        'playersPerSide': 6,
        'coverPhotoId': null,
        'averageRating': null,
        'reviewCount': 0,
      }),
    ]);

    final cards = find.byType(BusinessPitchCard);
    Finder inCard(int index, String text) => find.descendant(
      of: cards.at(index),
      matching: find.textContaining(text, findRichText: true),
    );
    expect(cards, findsNWidgets(2));
    for (final text in ['A Sahası', "Kapalı saha · 7'ye 7", '4,7', '38', 'Yayında']) {
      expect(inCard(0, text), findsWidgets, reason: text);
    }
    for (final text in ['B Sahası', "Açık saha · 6'ya 6"]) {
      expect(inCard(1, text), findsOneWidget, reason: text);
    }
    expect(tester.widgetList<AppPhoto>(find.byType(AppPhoto)).map((photo) => photo.url), [
      'http://test/api/photos/31/thumbnail',
      null,
    ]);
  });

  testWidgets('FR-17: dört durumun etiketi', (tester) async {
    await open(tester, [
      for (final (id, status) in [
        'UNPUBLISHED',
        'HOURS_MISSING',
        'PRICES_MISSING',
        'PUBLISHED',
      ].indexed)
        pitchSummaryJson(id + 1, {'status': status}),
    ]);
    expect(
      tester.widgetList<StatusTag>(find.byType(StatusTag)).map((tag) => (tag.text, tag.tone)),
      [
        ('Yayında değil', StatusTone.neutral),
        ('Çalışma saati eksik', StatusTone.negative),
        ('Fiyat eksik', StatusTone.negative),
        ('Yayında', StatusTone.positive),
      ],
    );
  });

  testWidgets('karta dokununca Saha düzenle açılır, dönünce liste yenilenir', (tester) async {
    await open(tester, [pitchSummaryJson(9)]);
    app.fakeApi.reply(200, pitchDetailJson());
    await tester.tap(find.byType(BusinessPitchCard));
    await tester.pumpAndSettle();
    expect(app.location, '/my-pitches/9');

    app.fakeApi.reply(200, [
      pitchSummaryJson(9, {'name': 'Yeni Ad'}),
    ]);
    await app.back(tester);
    expect(app.location, AppRoutes.myPitches);
    expect(find.text('Yeni Ad'), findsOneWidget);
  });

  testWidgets('yüklenirken üç kart iskeleti durur', (tester) async {
    await start(tester, Visitor.owner);
    final held = app.fakeApi.hold();
    app.router.router.go(AppRoutes.myPitches);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SkeletonCard), findsNWidgets(3));

    held.reply(200, [pitchSummaryJson(9)]);
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonCard), findsNothing);
  });

  testWidgets('sahip: boş ve hata durumunda da "Saha ekle" vardır', (tester) async {
    await open(tester, []);
    expect(find.byIcon(LucideIcons.landPlot), findsWidgets);
    expect(find.text('Henüz sahan yok'), findsOneWidget);
    expect(find.text('"Saha ekle" ile ilk sahanı ekle.'), findsOneWidget);
    expect(find.text('Saha ekle'), findsOneWidget);

    await app.go(tester, AppRoutes.calendar);
    app.fakeApi.offline();
    await app.go(tester, AppRoutes.myPitches);
    // Boş liste, yenileme düşse de durur.
    expect(find.text('Henüz sahan yok'), findsOneWidget);

    app.fakeApi.reply(200, []);
    await tester.tap(find.text('Saha ekle'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.newPitch);
  });

  testWidgets('sahip: ilk yükleme düşerse hata görünür, "Yeniden dene" yükler', (tester) async {
    await start(tester, Visitor.owner);
    app.fakeApi.offline();
    await app.go(tester, AppRoutes.myPitches);
    expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
    expect(find.text('Saha ekle'), findsOneWidget);

    app.fakeApi.reply(200, [pitchSummaryJson(9)]);
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(find.byType(BusinessPitchCard), findsOneWidget);
  });

  testWidgets('FR-10: çalışanda "Saha ekle" yoktur, boş yazısı farklıdır', (tester) async {
    await open(tester, [], visitor: Visitor.employee);
    expect(find.text('Henüz saha yok'), findsOneWidget);
    expect(find.text('İşletme sahibi saha ekleyince burada görünür.'), findsOneWidget);
    expect(find.text('Saha ekle'), findsNothing);
  });

  testWidgets('FR-10: çalışan yeni saha adresini açamaz', (tester) async {
    await start(tester, Visitor.employee);
    await app.go(tester, AppRoutes.newPitch);
    expect(app.location, AppRoutes.calendar);
    expect(app.fakeApi.requests, isEmpty);
  });

  testWidgets('FR-70: askıda kartların yerinde askı görünümü durur, kalkınca liste döner', (
    tester,
  ) async {
    await open(tester, [pitchSummaryJson(9)], visitor: Visitor.employee);

    await app.go(tester, AppRoutes.calendar);
    app.fakeApi.error('OWNER_SUSPENDED', status: 403);
    await app.go(tester, AppRoutes.myPitches);
    expect(find.byIcon(LucideIcons.lock), findsOneWidget);
    expect(find.text(_suspendedTitle), findsOneWidget);
    expect(find.text('Saha bilgileri şu an görüntülenemez ve değiştirilemez.'), findsOneWidget);
    expect(find.byType(BusinessPitchCard), findsNothing);
    expect(find.text('Yeniden dene'), findsNothing);
    expect(find.text('Sahalar'), findsWidgets);

    await app.go(tester, AppRoutes.calendar);
    app.fakeApi.reply(200, [pitchSummaryJson(9)]);
    await app.go(tester, AppRoutes.myPitches);
    expect(find.text(_suspendedTitle), findsNothing);
    expect(find.byType(BusinessPitchCard), findsOneWidget);
  });
}
