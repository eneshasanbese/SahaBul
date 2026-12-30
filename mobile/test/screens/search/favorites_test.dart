import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/pitch/favorite_pitch_card.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_card_json.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

void main() {
  late TestApp app;

  /// Saha arama'yı oyuncuyla açar ve Favorilerim'e geçer.
  Future<void> open(WidgetTester tester, List<Map<String, dynamic>> favorites) async {
    app = await openSearch(tester);
    app.fakeApi.reply(200, pageJson(favorites));
    await tester.selectTab('Favorilerim');
  }

  Finder heart(int id) => find.descendant(
    of: find.widgetWithText(FavoritePitchCard, 'İşletme $id'),
    matching: find.bySemanticsLabel('Favorilerden çıkar'),
  );

  Future<void> tapHeart(WidgetTester tester, int id) async {
    await tester.tap(heart(id));
    await tester.pump(const Duration(milliseconds: 50));
  }

  List<String> requests() => [for (final request in app.fakeApi.pitchRequests) '$request'];

  group('FR-24: Favorilerim', () {
    testWidgets('sekme ilk seçilince yüklenir; arama ve filtre yoktur', (tester) async {
      await open(tester, [pitchCardJson(7), pitchCardJson(3)]);
      expect(requests(), ['GET $favoritesPath']);
      expect(app.fakeApi.requests.single.query, {'page': 0, 'size': 20});
      expect(tester.cardNames, ['İşletme 7', 'İşletme 3']);
      expect(find.text('1.000–1.500 TL'), findsNWidgets(2));
      expect(find.byType(SearchField), findsNothing);
    });

    testWidgets('sekmeye ve ekrana dönünce yalnız açık sekme yenilenir', (tester) async {
      await open(tester, pitchCards(1, 2));
      app.fakeApi.reply(200, pageJson(pitchCards(1, 2)));
      await tester.selectTab('Tüm sahalar');
      app.fakeApi.requests.clear();

      final held = app.fakeApi.hold();
      await tester.selectTab('Favorilerim');
      expect(find.byType(SkeletonCard), findsNothing);
      held.reply(200, pageJson(pitchCards(1, 3)));
      await tester.pumpAndSettle();
      expect(tester.cardNames, hasLength(3));

      await tester.tap(find.text('İşletme 1'));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/1');
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await app.back(tester);
      expect(requests(), ['GET $favoritesPath', 'GET $favoritesPath']);
      expect(tester.cardNames, ['İşletme 1']);
    });

    testWidgets('sekmelerin kaydırma yeri ayrıdır', (tester) async {
      app = await openSearch(tester, pitches: pitchCards(1, 12));
      await tester.scrollList(300);
      final scrolled = tester.scrolled;
      app.fakeApi.reply(200, pageJson(pitchCards(1, 12)));
      await tester.selectTab('Favorilerim');
      expect(tester.scrolled, 0);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 12)));
      await tester.selectTab('Tüm sahalar');
      expect(tester.scrolled, scrolled);
    });

    testWidgets('sekme değişince klavye kapanır', (tester) async {
      app = await openSearch(tester);
      await tester.showKeyboard(tester.searchInput);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await tester.selectTab('Favorilerim');
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('favorisi olmayan oyuncuda boş durum görünür', (tester) async {
      await open(tester, []);
      expect(find.text('Henüz favori sahan yok'), findsOneWidget);
      expect(
        find.text('Saha sayfasındaki kalp simgesiyle sahayı buraya eklersin.'),
        findsOneWidget,
      );
    });

    testWidgets('filtredeki tarih ve saat favoriden açılan sayfaya geçmez', (tester) async {
      app = await openSearch(tester);
      await tester.openFilter();
      await tester.select('İl', 'İstanbul');
      await tester.select('Tarih', 'Paz 27 Aralık');
      await tester.select('Saat', '21:00');
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await tester.submit(showPitches);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await tester.selectTab('Favorilerim');
      expect(find.text('1.000–1.500 TL'), findsOneWidget);
      await tester.tap(find.text('İşletme 1'));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/1');
    });

    testWidgets('görünmeyen saha soluktur, açılmaz, favoriden çıkarılır', (tester) async {
      await open(tester, [hiddenPitchCardJson(1), pitchCardJson(2)]);
      expect(find.text('Şu an yayında değil'), findsOneWidget);
      expect(find.textContaining(' TL'), findsOneWidget);
      expect([for (final card in tester.cards) card.faded], [true, false]);
      await tester.tap(find.text('İşletme 1'));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches');

      app.fakeApi
        ..reply(204)
        ..reply(200, pageJson([pitchCardJson(2)]));
      await tester.tap(heart(1));
      await tester.pumpAndSettle();
      expect(requests().sublist(1), ['DELETE $favoritesPath/1', 'GET $favoritesPath']);
      expect(tester.cardNames, ['İşletme 2']);
    });
  });

  group('FR-24: favoriden çıkarma', () {
    testWidgets('kart cevap beklenmeden kalkar, sonra liste yenilenir', (tester) async {
      await open(tester, pitchCards(1, 3));
      final deletion = app.fakeApi.hold();
      await tapHeart(tester, 2);
      expect(tester.cardNames, ['İşletme 1', 'İşletme 3']);
      expect(app.location, '/pitches');

      final refresh = app.fakeApi.hold();
      deletion.reply(204);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.cardNames, ['İşletme 1', 'İşletme 3']);
      refresh.reply(200, pageJson([pitchCardJson(1), pitchCardJson(3)]));
      await tester.pumpAndSettle();
      expect(requests(), ['GET $favoritesPath', 'DELETE $favoritesPath/2', 'GET $favoritesPath']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('bağlantı yoksa kart yerine döner; "Yeniden dene" kaldırır', (tester) async {
      await open(tester, pitchCards(1, 3));
      app.fakeApi.offline();
      await tester.tap(heart(2));
      await tester.pumpAndSettle();
      expect(tester.cardNames, ['İşletme 1', 'İşletme 2', 'İşletme 3']);
      expect(find.byType(SnackBar), findsOneWidget);

      app.fakeApi
        ..reply(204)
        ..reply(200, pageJson([pitchCardJson(1), pitchCardJson(3)]));
      await tester.tap(stripText('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(requests().where((request) => request == 'DELETE $favoritesPath/2'), hasLength(2));
      expect(tester.cardNames, ['İşletme 1', 'İşletme 3']);
    });

    testWidgets('art arda çıkarılan iki kart, ilkinin yenilemesiyle geri gelmez', (tester) async {
      await open(tester, pitchCards(1, 3));
      final first = app.fakeApi.hold();
      await tapHeart(tester, 1);
      final second = app.fakeApi.hold();
      await tapHeart(tester, 2);
      expect(tester.cardNames, ['İşletme 3']);

      app.fakeApi.reply(200, pageJson(pitchCards(2, 2)));
      first.reply(204);
      await tester.pumpAndSettle();
      expect(tester.cardNames, ['İşletme 3']);

      // İkincinin cevabı kaybolur; kart, yenilenmiş listedeki yerine döner.
      second.offline();
      await tester.pumpAndSettle();
      expect(tester.cardNames, ['İşletme 2', 'İşletme 3']);
    });

    testWidgets('yenilenemeyen listede de düşen silmenin kartı geri gelir', (tester) async {
      await open(tester, pitchCards(1, 3));
      final first = app.fakeApi.hold();
      await tapHeart(tester, 1);
      final second = app.fakeApi.hold();
      await tapHeart(tester, 2);
      app.fakeApi.offline();
      first.reply(204);
      await tester.pumpAndSettle();
      second.offline();
      await tester.pumpAndSettle();
      expect(tester.cardNames, ['İşletme 2', 'İşletme 3']);
    });

    testWidgets('son kart çıkınca boş durum hemen görünür', (tester) async {
      await open(tester, pitchCards(1, 1));
      final deletion = app.fakeApi.hold();
      await tapHeart(tester, 1);
      expect(find.text('Henüz favori sahan yok'), findsOneWidget);
      app.fakeApi.reply(200, pageJson([]));
      deletion.reply(204);
      await tester.pumpAndSettle();
      expect(find.text('Henüz favori sahan yok'), findsOneWidget);
    });

    testWidgets('görünen kart kalmaz ama devamı varsa iskelet görünür', (tester) async {
      app = await openSearch(tester);
      app.fakeApi
        ..reply(200, pageJson(pitchCards(1, 1), hasNext: true))
        // Kısa listenin devamı hemen istenir.
        ..offline();
      await tester.selectTab('Favorilerim');
      final deletion = app.fakeApi.hold();
      await tapHeart(tester, 1);
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      app.fakeApi.reply(200, pageJson(pitchCards(2, 1)));
      deletion.reply(204);
      await tester.pumpAndSettle();
      expect(tester.cardNames, ['İşletme 2']);
    });

    testWidgets('silinirken ekran kapanırsa hata çıkmaz', (tester) async {
      await open(tester, pitchCards(1, 1));
      final deletion = app.fakeApi.hold();
      await tapHeart(tester, 1);
      await tester.pumpWidget(const SizedBox());
      deletion.offline();
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
