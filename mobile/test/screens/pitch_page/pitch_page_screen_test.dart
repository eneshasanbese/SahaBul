import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/map_link.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/bars/bottom_panel.dart';
import 'package:sahabul/widgets/cards/rating_summary.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/cards/stars.dart';
import 'package:sahabul/widgets/filled_icon.dart';
import 'package:sahabul/widgets/pitch/feature_tag.dart';
import 'package:sahabul/widgets/pitch/photo_header.dart';
import 'package:sahabul/widgets/pitch/rating_link.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/text/inner_header.dart';
import 'package:sahabul/widgets/text/plain_text.dart';
import 'package:sahabul/widgets/text/text_link.dart';
import 'package:sahabul/widgets/text/centered_line.dart';

import '../../support/pitch_page_screen.dart';
import '../../support/screen.dart';

const _notPublished = 'Saha şu an yayında değil';

/// Fotoğraf alanındaki noktalar; görünen fotoğrafınki `true`.
List<bool> _dots(WidgetTester tester) => [
  for (final box in tester.widgetList<Container>(
    find.descendant(of: find.byType(PhotoHeader), matching: find.byType(Container)),
  ))
    (box.decoration! as BoxDecoration).color == Colors.white,
];

void main() {
  group('Sayfa', () {
    testWidgets('saha ve saatler birlikte istenir', (tester) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      final pitch = app.fakeApi.hold();
      final slots = app.fakeApi.hold();
      await app.logIn(tester, Visitor.player);
      app.router.router.push('/pitches/4');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath']);
      slots.reply(200, daySlotsJson());
      pitch.reply(200, pitchPageJson());
      await tester.pumpAndSettle();
      expect(tester.hours, ['×20:00', '21:00', '22:00', '23:00']);
    });

    testWidgets('FR-15, FR-17: parçalar Ekran 8\'deki sıra ve yazılarla çizilir', (tester) async {
      await openPitchPage(tester);

      _expectInOrder(tester, [
        find.byType(PhotoHeader),
        find.text('Merkez Halı Saha').first,
        find.text('A Sahası · Kadıköy, İstanbul'),
        find.byType(RatingLink),
        find.text('Kapalı saha'),
        find.text('Sentetik çim.'),
        find.text('Adres'),
        find.text('Örnek Mah. 1. Sok. No: 1'),
        find.text('Kadıköy / İstanbul'),
        find.text('Yol tarifi'),
        find.text('Fiyatlar'),
        find.text('Hafta içi gündüz'),
        find.text('900 TL'),
        find.text('Hafta sonu gündüz'),
        find.text('1.200 TL'),
        find.text('Akşam fiyatı başlangıcı: 18:00. Hafta sonu: cumartesi ve pazar.'),
        find.text('Saat seç'),
        find.text('Bugün'),
        find.text('21:00'),
        find.text('Boş'),
        find.text('Yorumlar'),
        find.byType(RatingSummary),
        find.text('Zemin çok iyi.'),
        find.text('Teşekkür ederiz.'),
        find.text('Duşlar temiz.'),
        find.text('Bütün yorumları gör (38)', findRichText: true),
      ]);
      expect(tester.getTopLeft(find.text('1.500 TL')).dx, greaterThan(180));
      expect(tester.getTopLeft(find.text('1.800 TL')).dx, greaterThan(180));
      expect(
        [
          for (final tag in tester.widgetList<FeatureTag>(find.byType(FeatureTag)))
            (tag.icon, tag.text),
        ],
        [
          (LucideIcons.warehouse, 'Kapalı saha'),
          (LucideIcons.users, "7'ye 7"),
          (LucideIcons.showerHead, 'Duş'),
          (LucideIcons.squareParking, 'Otopark'),
        ],
      );
      expect(find.text('Seçili'), findsNothing);
      expect(find.byType(BottomPanel), findsNothing);
      expect(find.byType(InnerHeader), findsNothing);
    });

    testWidgets('yorum kartında yazan, Türkiye tarihi, yıldız ve cevap vardır', (tester) async {
      await openPitchPage(tester);

      final cards = tester.widgetList<ReviewCard>(find.byType(ReviewCard)).toList();
      expect(
        [for (final card in cards) (card.name, card.stars)],
        [('Örnek Oyuncu', 5), ('Deneme Oyuncu', 4)],
      );
      expect(cards.first.replies.single.isBusiness, isTrue);
      expect(find.text('21 Aralık'), findsOneWidget);
      expect(find.text('22 Aralık'), findsOneWidget);
      expect(find.text('2 Kasım 2025'), findsOneWidget);
      expect(find.text('İşletme'), findsOneWidget);
      expect(find.text('Cevap yaz'), findsNothing);
      expect(cards.every((card) => card.flag == null), isTrue);
      expect(find.byType(Stars), findsNWidgets(3));
    });

    testWidgets('olmayan özellik, açıklama ve fotoğraf için boş yer kalmaz', (tester) async {
      await openPitchPage(
        tester,
        pitch: pitchPageJson({
          'covered': false,
          'hasShower': false,
          'hasParking': false,
          'description': null,
          'photoIds': <int>[],
        }),
      );

      expect(
        [
          for (final tag in tester.widgetList<FeatureTag>(find.byType(FeatureTag)))
            (tag.icon, tag.text),
        ],
        [(LucideIcons.sun, 'Açık saha'), (LucideIcons.users, "7'ye 7")],
      );
      expect(find.byType(PlainText), findsNothing);
      expect(find.byIcon(LucideIcons.image), findsOneWidget);
      expect(find.byType(PageView), findsNothing);
      // Aralık 13, bölüm başlığının üstündeki fazladan boşluk 9.
      expect(
        tester.getTopLeft(find.text('Adres')).dy -
            tester.getBottomLeft(find.byType(FeatureTag).last).dy,
        13 + 9,
      );
    });

    testWidgets('fotoğraflar büyük hâliyle, sırayla kaydırılır; nokta görüneni gösterir', (
      tester,
    ) async {
      await openPitchPage(tester);

      expect(tester.widget<PhotoHeader>(find.byType(PhotoHeader)).photoUrls, [
        'http://test/api/photos/31',
        'http://test/api/photos/28',
      ]);
      expect(_dots(tester), [true, false]);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(_dots(tester), [false, true]);
    });

    testWidgets('tek fotoğrafta da bir nokta görünür', (tester) async {
      await openPitchPage(
        tester,
        pitch: pitchPageJson({
          'photoIds': [31],
        }),
      );

      expect(_dots(tester), [true]);
    });

    testWidgets('FR-46: puan bağlantısı ve "Bütün yorumları gör" yorumları açar', (tester) async {
      final app = await openPitchPage(tester);

      await tester.tap(find.byType(RatingLink));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/4/reviews');

      app.fakeApi.reply(200, daySlotsJson());
      await app.back(tester);
      final link = tester.widget<CenteredLine>(find.byType(CenteredLine)).link;
      expect(link, isA<TextLink>().having((link) => link.text, 'text', 'Bütün yorumları gör (38)'));
      link!.onTap();
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/4/reviews');
    });

    testWidgets('FR-46: yorum yoksa puan, özet ve bağlantı da yoktur', (tester) async {
      await openPitchPage(
        tester,
        pitch: pitchPageJson({
          'averageRating': null,
          'reviewCount': 0,
          'latestReviews': <Object>[],
        }),
      );

      expect(find.text('Henüz puan yok'), findsOneWidget);
      expect(find.text('Henüz yorum yok.'), findsOneWidget);
      expect(find.byType(RatingSummary), findsNothing);
      expect(find.byType(CenteredLine), findsNothing);
    });

    testWidgets('kayınca iç başlık çıkar, içerik oynamaz; geri kayınca kalkar', (tester) async {
      final app = await openPitchPage(tester, size: const Size(360, 640));
      final scroll = find.byType(SingleChildScrollView).first;
      Finder inHeader(Finder finder) =>
          find.descendant(of: find.byType(InnerHeader), matching: finder);

      await _scrollBy(tester, scroll, 225);
      expect(find.byType(InnerHeader), findsNothing);
      final before = tester.getTopLeft(find.text('Adres')).dy;
      await _scrollBy(tester, scroll, 10);
      expect(inHeader(find.text('Merkez Halı Saha')), findsOneWidget);
      expect(tester.getTopLeft(find.text('Adres')).dy, before - 10);

      app.fakeApi.when('PUT', favoritePath, 204);
      await tester.tap(inHeader(find.bySemanticsLabel('Favorilere ekle')));
      await tester.pumpAndSettle();
      expect(app.fakeApi.log, ['PUT $favoritePath']);
      expect(inHeader(find.byType(FilledIcon)), findsOneWidget);

      await _scrollBy(tester, scroll, -10);
      expect(find.byType(InnerHeader), findsNothing);
      await _scrollBy(tester, scroll, 10);
      await tester.tap(inHeader(find.bySemanticsLabel('Geri')));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.pitches);
    });

    testWidgets('FR-09: girişsizde kalp hiç yoktur', (tester) async {
      await openPitchPage(tester, visitor: Visitor.guest, size: const Size(360, 640));

      expect(find.bySemanticsLabel(RegExp('Favori')), findsNothing);
      await _scrollBy(tester, find.byType(SingleChildScrollView).first, 300);
      expect(find.byType(InnerHeader), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Favori')), findsNothing);
    });

    testWidgets('FR-23: "Yol tarifi" haritayı adresle açar; açılamazsa bilgi verir', (
      tester,
    ) async {
      await openPitchPage(tester);
      final launch = MapLink.launch;
      addTearDown(() => MapLink.launch = launch);
      final opened = <Uri>[];
      var works = true;
      MapLink.launch = (url) async {
        opened.add(url);
        return works;
      };
      await tester.tap(find.text('Yol tarifi'));
      await tester.pumpAndSettle();
      expect(opened.single.queryParameters['query'], 'Örnek Mah. 1. Sok. No: 1, Kadıköy, İstanbul');
      expect(find.text('Harita açılamadı.'), findsNothing);

      works = false;
      await tester.tap(find.text('Yol tarifi'));
      await tester.pumpAndSettle();
      expect(find.text('Harita açılamadı.'), findsOneWidget);
      expect(find.text('Yeniden dene'), findsNothing);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken iskelet durur, geri düğmesi çalışır', (tester) async {
      setScreen(tester, const Size(360, 740));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi
        ..hold()
        ..hold();
      await app.logIn(tester, Visitor.player);
      app.router.router.push('/pitches/4');
      await tester.pumpAndSettle();

      expect(
        [for (final box in tester.widgetList<SkeletonBox>(find.byType(SkeletonBox))) box.height],
        [26, 14, 30, 74, 74],
      );
      expect(tester.getSize(find.byType(PhotoHeader)), const Size(360, 230));
      expect(find.bySemanticsLabel(RegExp('Favori')), findsNothing);

      await tester.tap(find.bySemanticsLabel('Geri'));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.pitches);
    });

    for (final (title, offline) in const [
      ('Bağlantı kurulamadı', true),
      ('Bir sorun oluştu', false),
    ]) {
      testWidgets('"$title" görünümünden saha ve saatler yeniden istenir', (tester) async {
        setScreen(tester, const Size(360, 1800));
        final app = pitchPageApp();
        await app.pump(tester);
        for (var i = 0; i < 2; i++) {
          offline ? app.fakeApi.offline() : app.fakeApi.reply(500);
        }
        await showPitchPage(tester, app, Visitor.player);

        expect(find.text(title), findsOneWidget);
        expect(tester.widget<InnerHeader>(find.byType(InnerHeader)).title, isEmpty);
        expect(find.byType(PhotoHeader), findsNothing);

        app.fakeApi
          ..reply(200, pitchPageJson())
          ..reply(200, daySlotsJson());
        await tester.tap(find.text('Yeniden dene'));
        await tester.pumpAndSettle();
        expect(find.text('Sentetik çim.'), findsOneWidget);
        expect(tester.hours, hasLength(4));
      });
    }

    testWidgets('dönüşte bağlantı yoksa eski bilgi kalır', (tester) async {
      final app = await openPitchPage(tester);
      await app.push(tester, '/pitches/4/reviews');
      app.fakeApi
        ..when('GET', pitchPath, 500)
        ..offline();
      await app.back(tester);

      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath']);
      expect(find.text('Sentetik çim.'), findsOneWidget);
      expect(tester.hours, hasLength(4));
    });

    testWidgets('dönüşte yeni bilgi yazılır', (tester) async {
      final app = await openPitchPage(tester);
      await app.push(tester, '/pitches/4/reviews');
      app.fakeApi
        ..when('GET', pitchPath, 200, pitchPageJson({'description': 'Çim yenilendi.'}))
        ..reply(200, daySlotsJson(slots: [slotJson(26, 23)]));
      await app.back(tester);

      expect(find.text('Çim yenilendi.'), findsOneWidget);
      expect(tester.hours, ['23:00']);
    });
  });

  group('Saha yayında değil', () {
    void expectNotPublished(WidgetTester tester) {
      expect(find.text(_notPublished), findsOneWidget);
      expect(find.text('Başka bir saha seçebilirsin.'), findsOneWidget);
      expect(find.byIcon(LucideIcons.landPlot), findsOneWidget);
      expect(find.text('Yeniden dene'), findsNothing);
      expect(find.byType(PhotoHeader), findsNothing);
      expect(find.byType(BottomPanel), findsNothing);
    }

    testWidgets('açılışta; geri simgesi önceki ekrana döner', (tester) async {
      setScreen(tester, const Size(360, 740));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi
        ..error('NOT_FOUND', status: 404)
        ..error('NOT_FOUND', status: 404);
      await showPitchPage(tester, app, Visitor.player);
      expectNotPublished(tester);

      await tester.tap(find.bySemanticsLabel('Geri'));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.pitches);
    });

    const notFound = {'status': 404, 'code': 'NOT_FOUND', 'fieldErrors': <Object>[]};

    testWidgets('dönüşte', (tester) async {
      final app = await openPitchPage(tester);
      await app.push(tester, '/pitches/4/reviews');
      app.fakeApi
        ..when('GET', pitchPath, 404, notFound)
        ..offline();
      await app.back(tester);
      expectNotPublished(tester);
    });

    testWidgets('öne gelince yalnız saatlerden anlaşılsa da', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi.error('NOT_FOUND', status: 404);
      await app.reopen(tester);
      expectNotPublished(tester);
    });

    testWidgets('başka gün seçince', (tester) async {
      final app = await openPitchPage(tester);
      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.tapDay(28);
      expectNotPublished(tester);
    });

    testWidgets('favoriye eklerken', (tester) async {
      final app = await openPitchPage(tester);
      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.tap(find.bySemanticsLabel('Favorilere ekle'));
      await tester.pumpAndSettle();
      expectNotPublished(tester);
    });

    testWidgets('saat ayırırken', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.tapReserve();
      expectNotPublished(tester);
    });
  });

  group('FR-24: favori', () {
    Finder heart({required bool filled}) =>
        find.bySemanticsLabel(filled ? 'Favorilerden çıkar' : 'Favorilere ekle');

    testWidgets('kalp cevabı beklemeden değişir', (tester) async {
      final app = await openPitchPage(tester);
      expect(heart(filled: false), findsOneWidget);

      final adding = app.fakeApi.hold();
      await tester.tap(heart(filled: false));
      await tester.pump();
      expect(heart(filled: true), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(app.fakeApi.log, ['PUT $favoritePath']);
      adding.reply(204);
      await tester.pumpAndSettle();
      expect(heart(filled: true), findsOneWidget);
    });

    testWidgets('favorideki saha favorilerden çıkarılır', (tester) async {
      final app = await openPitchPage(tester, pitch: pitchPageJson({'favorite': true}));
      app.fakeApi.reply(204);
      await tester.tap(heart(filled: true));
      await tester.pumpAndSettle();
      expect(app.fakeApi.log, ['DELETE $favoritePath']);
      expect(heart(filled: false), findsOneWidget);
    });

    testWidgets('hatada eski hâline döner; "Yeniden dene" yeniden ekler', (tester) async {
      final app = await openPitchPage(tester);
      app.fakeApi.offline();
      await tester.tap(heart(filled: false));
      await tester.pumpAndSettle();
      expect(heart(filled: false), findsOneWidget);
      expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);

      app.fakeApi.reply(204);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(heart(filled: true), findsOneWidget);
      expect(app.fakeApi.log, ['PUT $favoritePath', 'PUT $favoritePath']);
    });

    testWidgets('üç hızlı dokunuşta istekler üst üste binmez, son durum doğrudur', (tester) async {
      final app = await openPitchPage(tester);
      final adding = app.fakeApi.hold();
      for (final filled in [false, true, false]) {
        await tester.tap(heart(filled: filled));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 100));
      expect(app.fakeApi.log, ['PUT $favoritePath']);

      adding.reply(204);
      await tester.pumpAndSettle();
      expect(app.fakeApi.log, ['PUT $favoritePath']);
      expect(heart(filled: true), findsOneWidget);
    });

    testWidgets('istek sürerken vazgeçilirse ardından çıkarma isteği gider', (tester) async {
      final app = await openPitchPage(tester);
      final adding = app.fakeApi.hold();
      await tester.tap(heart(filled: false));
      await tester.pump();
      await tester.tap(heart(filled: true));
      await tester.pump();
      app.fakeApi.offline();
      adding.reply(204);
      await tester.pumpAndSettle();

      expect(app.fakeApi.log, ['PUT $favoritePath', 'DELETE $favoritePath']);
      // Eklendi, çıkarılamadı: backend'in bildiği son hâl görünür.
      expect(heart(filled: true), findsOneWidget);
      expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);
    });

    testWidgets('yapılamayan ekleme sürerken vazgeçildiyse şerit çıkmaz', (tester) async {
      final app = await openPitchPage(tester);
      final adding = app.fakeApi.hold();
      await tester.tap(heart(filled: false));
      await tester.pump();
      await tester.tap(heart(filled: true));
      await tester.pump();
      adding.offline();
      await tester.pumpAndSettle();

      expect(heart(filled: false), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(app.fakeApi.log, ['PUT $favoritePath']);
    });

    testWidgets('eklemeden önce istenen eski cevap kalbi değiştirmez, sonraki değiştirir', (
      tester,
    ) async {
      final app = await openPitchPage(tester);
      // Hazır cevaplar sıraya girmez; saha bu testte sırayla cevaplanır.
      final fakeApi = app.fakeApi..answerInOrder('GET', pitchPath);
      final stale = fakeApi.hold();
      fakeApi.reply(200, daySlotsJson());
      await app.reopen(tester);
      final adding = fakeApi.hold();
      await tester.tap(heart(filled: false));
      await tester.pump();
      adding.reply(204);
      await tester.pumpAndSettle();
      stale.reply(200, pitchPageJson({'description': 'Yeni açıklama.'}));
      await tester.pumpAndSettle();
      expect(find.text('Yeni açıklama.'), findsOneWidget);
      expect(heart(filled: true), findsOneWidget);

      fakeApi
        ..reply(200, pitchPageJson())
        ..reply(200, daySlotsJson());
      await app.reopen(tester);
      expect(heart(filled: false), findsOneWidget);
    });

    testWidgets('ekleme sürerken istenip gelen eski cevap da kalbi değiştirmez', (tester) async {
      final app = await openPitchPage(tester);
      final adding = app.fakeApi.hold();
      await tester.tap(heart(filled: false));
      await tester.pump();
      app.fakeApi.reply(200, daySlotsJson());
      await app.reopen(tester);
      expect(heart(filled: true), findsOneWidget);
      adding.reply(204);
      await tester.pumpAndSettle();
      expect(heart(filled: true), findsOneWidget);
    });
  });
}

/// Parçalar yukarıdan aşağıya bu sıradadır.
void _expectInOrder(WidgetTester tester, List<Finder> parts) {
  var last = -1.0;
  for (final part in parts) {
    expect(part, findsOneWidget);
    final top = tester.getTopLeft(part).dy;
    expect(top, greaterThan(last), reason: '$part');
    last = top;
  }
}

/// Parmağın başlangıçta kaybettiği mesafe olmadan kaydırır.
Future<void> _scrollBy(WidgetTester tester, Finder scroll, double distance) async {
  final position = Scrollable.of(
    tester.element(find.descendant(of: scroll, matching: find.byType(PhotoHeader))),
  ).position;
  position.jumpTo(position.pixels + distance);
  await tester.pumpAndSettle();
}
