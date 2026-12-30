import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/states/error_view.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_card_json.dart';
import '../../support/search_screen.dart';

const _page = {'page': 0, 'size': 20};

void main() {
  group('FR-09, FR-17: liste', () {
    testWidgets('girişsizde sekme yoktur, favoriler istenmez', (tester) async {
      final app = await openSearch(tester, visitor: Visitor.guest);
      expect(find.byType(AppTabs), findsNothing);
      expect(tester.cardNames, ['İşletme 1', 'İşletme 2']);

      app.fakeApi.reply(200, pageJson(pitchCards(1, 2)));
      await app.go(tester, AppRoutes.login);
      await app.go(tester, AppRoutes.pitches);
      expect('${app.fakeApi.pitchRequests.single}', 'GET $searchPath');
    });

    testWidgets('oyuncuda Tüm sahalar seçili gelir, favoriler istenmez', (tester) async {
      final app = searchApp();
      await app.pump(tester);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await showSearchScreen(tester, app, Visitor.player);
      final tabs = tester.widget<AppTabs>(find.byType(AppTabs));
      expect(tabs.labels, ['Tüm sahalar', 'Favorilerim']);
      expect(tabs.selected, 0);
      expect('${app.fakeApi.requests.single}', 'GET $searchPath');
      expect(app.fakeApi.requests.single.query, _page);
      expect(tester.widget<SearchField>(find.byType(SearchField)).hint, 'Saha veya işletme adı');
    });

    testWidgets('kartta ad, ilçe, puan, fiyat aralığı ve küçük fotoğraf vardır', (tester) async {
      await openSearch(
        tester,
        pitches: [
          pitchCardJson(1),
          pitchCardJson(2, {'averageRating': null, 'reviewCount': 0, 'highestPrice': 1000}),
          pitchCardJson(3, {'lowestPrice': 1250.5}),
        ],
      );
      expect(find.text('A Sahası · Kadıköy'), findsNWidgets(3));
      expect(find.text('4,6'), findsNWidgets(2));
      expect(find.text('(38 yorum)'), findsNWidgets(2));
      expect(find.text('Henüz puan yok'), findsOneWidget);
      expect(find.text('1.000–1.500 TL'), findsOneWidget);
      expect(find.text('1.000 TL'), findsOneWidget);
      expect(find.text('1.250,50–1.500 TL'), findsOneWidget);
      expect(tester.cards.first.photoUrl, isNull);
      expect([for (final card in tester.cards) card.corner], everyElement(isNull));
    });

    testWidgets('kartta kapağın küçük kopyası kullanılır', (tester) async {
      await openSearch(
        tester,
        pitches: [
          pitchCardJson(1, {'coverPhotoId': 31}),
        ],
      );
      expect(tester.cards.single.photoUrl, 'http://test/api/photos/31/thumbnail');
      // Testte fotoğraf indirilemez.
      tester.takeException();
    });

    testWidgets('ikinci sayfa kaydırınca gelir', (tester) async {
      final app = await openSearch(tester, pitches: pitchCards(1, 20), hasNext: true);
      app.fakeApi.reply(200, pageJson(pitchCards(21, 1), page: 1));
      await tester.scrollList(5000);
      await tester.scrollList(500);
      expect(app.fakeApi.pitchRequests.single.query, {'page': 1, 'size': 20});
      expect(find.text('İşletme 21'), findsOneWidget);
    });

    testWidgets('gelmeyen devam kendiliğinden yeniden istenmez', (tester) async {
      final app = await openSearch(tester, pitches: pitchCards(1, 20), hasNext: true);
      app.fakeApi.offline();
      await tester.scrollList(5000);
      await tester.scrollList(500);
      expect(find.textContaining('Devamı yüklenemedi.', findRichText: true), findsOneWidget);
      await tester.scrollList(-300);
      await tester.scrollList(500);
      expect(app.fakeApi.pitchRequests, hasLength(1));
    });

    testWidgets('kart Saha sayfasını açar; dönünce liste yerinde kalır ve yenilenir', (
      tester,
    ) async {
      final app = await openSearch(tester, pitches: pitchCards(1, 12));
      await tester.scrollList(300);
      final scrolled = tester.scrolled;
      expect(scrolled, greaterThan(200));
      await tester.tap(find.text('İşletme 5'));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/5');

      final held = app.fakeApi.hold();
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SkeletonCard), findsNothing);
      held.offline();
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests, hasLength(1));
      expect(tester.cardNames, contains('İşletme 5'));
      expect(tester.scrolled, scrolled);
    });
  });

  testWidgets('sahadan dönünce aramanın klavyesi geri gelmez', (tester) async {
    final app = await openSearch(tester);
    await tester.showKeyboard(tester.searchInput);
    await tester.tap(find.text('İşletme 1'));
    await tester.pumpAndSettle();
    app.fakeApi.reply(200, pageJson(pitchCards(1, 2)));
    await app.back(tester);
    expect(find.text('İşletme 1'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  group('FR-22: ad araması', () {
    testWidgets('yazma bitince tek istek gider, sonuç sayısı yazar', (tester) async {
      final app = await openSearch(tester);
      expect(find.textContaining('saha bulundu'), findsNothing);
      await tester.type('mer', wait: 300);
      await tester.type(' merkez ', wait: 399);
      expect(app.fakeApi.pitchRequests, isEmpty);

      app.fakeApi.reply(200, pageJson(pitchCards(1, 2), totalItems: 1234));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests.single.query, {'search': 'merkez', ..._page});
      expect(find.text('1.234 saha bulundu'), findsOneWidget);
      expect(tester.filterCount, 0);
    });

    testWidgets('yalnız boşluk istek göndermez, silmek bütün listeyi getirir', (tester) async {
      final app = await openSearch(tester);
      await tester.type('   ');
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests, isEmpty);

      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await tester.type('mer');
      await tester.pumpAndSettle();
      app.fakeApi.reply(200, pageJson(pitchCards(1, 2)));
      await tester.type('');
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests.last.query, _page);
      expect(find.textContaining('saha bulundu'), findsNothing);
    });

    testWidgets('arama değişince liste en üstten başlar', (tester) async {
      final app = await openSearch(tester, pitches: pitchCards(1, 12));
      await tester.scrollList(300);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 12)));
      await tester.type('mer');
      await tester.pumpAndSettle();
      expect(tester.scrolled, 0);
    });

    testWidgets('ekran kapanınca bekleyen arama gitmez', (tester) async {
      final app = await openSearch(tester, visitor: Visitor.guest);
      await tester.type('mer', wait: 100);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(app.fakeApi.pitchRequests, isEmpty);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken ve bağlantı yokken arama alanı yerinde kalır', (tester) async {
      final app = await openSearch(tester);
      final place = tester.getRect(find.byType(SearchField));
      final held = app.fakeApi.hold();
      await tester.type('mer');
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      expect(tester.getRect(find.byType(SearchField)), place);

      held.offline();
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsOneWidget);
      expect(tester.getRect(find.byType(SearchField)), place);
      expect(find.textContaining('saha bulundu'), findsNothing);

      app.fakeApi.reply(200, pageJson(pitchCards(3, 1)));
      await tester.submit('Yeniden dene');
      expect(tester.cardNames, ['İşletme 3']);
      expect(app.fakeApi.pitchRequests.last.query['search'], 'mer');
    });

    testWidgets('sonuç yoksa boş durum görünür, sayı yazmaz', (tester) async {
      final app = await openSearch(tester);
      app.fakeApi.reply(200, pageJson([]));
      await tester.type('yok');
      await tester.pumpAndSettle();
      expect(find.text('Uygun saha bulunamadı'), findsOneWidget);
      expect(find.text('Aramayı veya filtreleri değiştirip yeniden dene.'), findsOneWidget);
      expect(find.byType(SearchField), findsOneWidget);
      expect(find.textContaining('saha bulundu'), findsNothing);
    });
  });
}
