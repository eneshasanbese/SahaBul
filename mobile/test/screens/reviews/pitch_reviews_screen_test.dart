import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/rating_summary.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/cards/role_tag.dart';
import 'package:sahabul/widgets/cards/stars.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_page_screen.dart';
import '../../support/review_json.dart';
import '../../support/review_screens.dart';
import '../../support/test_app.dart';

void main() {
  const replyPath = '/api/reviews/2/replies';
  const removedText = 'Yorum kaldırıldığı için cevap yazılamaz.';
  const hiddenTitle = 'Saha şu an yayında değil';
  final sheet = find.byType(SheetFrame);

  Finder inSheet(String text) =>
      find.descendant(of: sheet, matching: find.text(text, findRichText: true));

  String statusTitle(WidgetTester tester) =>
      tester.widget<StatusView>(find.byType(StatusView)).title;

  List<Map<String, dynamic>> reviews(int from, int count) => [
    for (var id = from; id < from + count; id++) reviewJson(id),
  ];

  /// 2. yoruma [texts] yazılmış hâli.
  Map<String, dynamic> replied(List<String> texts) => reviewJson(2, {
    'replies': [for (final (index, text) in texts.indexed) replyJson(index, text)],
  });

  group('FR-46: yorumlar', () {
    testWidgets('özet ve kartlar yıldız, tarih ve cevaplarla çizilir', (tester) async {
      final app = await startReviews(tester);
      app.fakeApi.reply(
        200,
        pitchReviewsJson([
          reviewJson(1, {
            'rating': 5,
            // Türkiye'de 21 Aralık 00:30.
            'createdAt': '2026-12-20T21:30:00Z',
            'replies': [
              replyJson(1, 'Bence de', name: 'Deneme Oyuncu'),
              replyJson(2, 'Teşekkürler', name: 'Merkez Halı Saha', business: true),
            ],
          }),
          reviewJson(2, {'createdAt': '2025-11-02T08:00:00Z'}),
        ]),
      );
      await app.push(tester, AppRoutes.pitchReviews(4));
      expect(app.fakeApi.requests.single.path, reviewsPath);
      expect(app.fakeApi.requests.single.query, {'page': 0, 'size': 20});

      expect(find.widgetWithText(InnerHeader, 'Yorumlar'), findsOneWidget);
      final summary = tester.widget<RatingSummary>(find.byType(RatingSummary));
      expect((summary.average, summary.count), (4.6, 38));
      expect(summary.title, 'Merkez Halı Saha · A Sahası');
      expect(tester.comments, ['Yorum 1', 'Yorum 2']);
      final first = find.byType(ReviewCard).first;
      expect(
        tester.widget<Stars>(find.descendant(of: first, matching: find.byType(Stars))).filled,
        5,
      );
      expect(find.text('21 Aralık'), findsOneWidget);
      expect(find.text('2 Kasım 2025'), findsOneWidget);
      expect(find.text('Bence de'), findsOneWidget);
      expect(find.byType(RoleTag), findsOneWidget);
      expect(find.widgetWithText(RoleTag, 'İşletme'), findsOneWidget);
    });

    for (final (visitor, count) in const [
      (Visitor.guest, 0),
      (Visitor.player, 2),
      (Visitor.owner, 2),
      (Visitor.employee, 0),
    ]) {
      testWidgets('FR-47: ${visitor.name} $count yorumda "Cevap yaz" görür', (tester) async {
        await openReviews(tester, pitchReviewsJson(reviews(1, 2)), visitor: visitor);
        expect(tester.reviews, hasLength(2));
        expect(find.text('Cevap yaz'), findsNWidgets(count));
        expect(tester.reviews.every((review) => review.flag == null), isTrue);
      });
    }

    testWidgets('FR-09: saha sayfasındaki "Bütün yorumları gör" açar', (tester) async {
      final app = await openPitchPage(
        tester,
        visitor: Visitor.guest,
        screens: {pitchReviewsPath: screenBuilders[pitchReviewsPath]!},
      );
      app.fakeApi.reply(200, pitchReviewsJson(reviews(1, 1)));
      final link = find.text('Bütün yorumları gör (38)', findRichText: true);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/4/reviews');
      expect(tester.comments, ['Yorum 1']);
    });

    testWidgets('ikinci sayfa tekrarsız gelir, özet son cevabınkidir', (tester) async {
      final app = await openReviews(tester, pitchReviewsJson(reviews(1, 20), hasNext: true));
      app.fakeApi.reply(200, pitchReviewsJson(reviews(20, 2), page: 1, count: 39));
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pumpAndSettle();
      expect(app.fakeApi.requests.single.query, {'page': 1, 'size': 20});
      expect(find.text('Yorum 20'), findsOneWidget);
      expect(find.text('Yorum 21'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 9000));
      await tester.pumpAndSettle();
      expect(tester.widget<RatingSummary>(find.byType(RatingSummary)).count, 39);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken dört kart iskeleti durur', (tester) async {
      final app = await startReviews(tester);
      final held = app.fakeApi.hold();
      app.router.router.push(AppRoutes.pitchReviews(4));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      expect(find.byType(InnerHeader), findsOneWidget);
      held.reply(200, pitchReviewsJson([]));
      await tester.pumpAndSettle();
      expect(statusTitle(tester), 'Henüz yorum yok');
      expect(
        find.text('Bu sahada oynayanlar maçtan sonra puan ve yorum yazabilir.'),
        findsOneWidget,
      );
    });

    testWidgets('bağlantı hatasında "Yeniden dene" yükler', (tester) async {
      final app = await startReviews(tester);
      app.fakeApi.offline();
      await app.push(tester, AppRoutes.pitchReviews(4));
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      app.fakeApi.reply(200, pitchReviewsJson(reviews(1, 1)));
      await tester.submit('Yeniden dene');
      expect(tester.comments, ['Yorum 1']);
    });

    testWidgets('görünmeyen saha yayında değil yazar', (tester) async {
      final app = await startReviews(tester, visitor: Visitor.guest);
      app.fakeApi.error('NOT_FOUND', status: 404);
      await app.push(tester, AppRoutes.pitchReviews(4));
      expect(statusTitle(tester), hiddenTitle);
      expect(find.text('Yeniden dene'), findsNothing);
    });

    testWidgets('FR-70: sahibi askıdaki çalışan askı görünümünü görür', (tester) async {
      final app = await startReviews(tester, visitor: Visitor.employee);
      app.fakeApi.error('OWNER_SUSPENDED', status: 403);
      await app.push(tester, AppRoutes.pitchReviews(4));
      expect(statusTitle(tester), 'İşletme sahibinin hesabı askıda');
    });
  });

  group('FR-47: cevap yazma', () {
    /// 1. ve 2. yorumun ekranında 2.'nin penceresini açar.
    Future<TestApp> openReply(WidgetTester tester, {Visitor visitor = Visitor.player}) async {
      final app = await openReviews(tester, pitchReviewsJson(reviews(1, 2)), visitor: visitor);
      await tester.tapReply('Yorum 2');
      expect(sheet, findsOneWidget);
      return app;
    }

    for (final visitor in const [Visitor.player, Visitor.owner]) {
      testWidgets('${visitor.name}: kırpılmış cevap gider, kart yerinde değişir', (tester) async {
        final app = await openReply(tester, visitor: visitor);
        expect(inSheet('0/500'), findsOneWidget);
        expect(
          inSheet('Cevabın, işletme adıyla ve "İşletme" etiketiyle görünür.'),
          visitor == Visitor.owner ? findsOneWidget : findsNothing,
        );
        expect(
          find.descendant(of: sheet, matching: find.textContaining('Oyuncu 2', findRichText: true)),
          findsOneWidget,
        );

        await tester.enter('Cevabın', '  Katılıyorum ');
        // O sırada başkası da cevap yazmıştır.
        app.fakeApi.reply(201, replied(['Önceki cevap', 'Katılıyorum']));
        await tester.submit('Gönder');
        expect(sheet, findsNothing);
        expect(app.fakeApi.paths, ['POST $replyPath']);
        expect(app.fakeApi.requests.single.body, {'text': 'Katılıyorum'});
        expect(tester.comments, ['Yorum 1', 'Yorum 2']);
        expect(
          [for (final reply in tester.reviews.last.replies) reply.text],
          ['Önceki cevap', 'Katılıyorum'],
        );
      });
    }

    testWidgets('boş veya yalnız boşluk cevapta istek gitmez; yazınca hata kalkar', (tester) async {
      final app = await openReply(tester);
      await tester.submit('Gönder');
      expect(tester.errorOf('Cevabın'), 'Cevabını yaz.');
      await tester.enter('Cevabın', '   ');
      await tester.submit('Gönder');
      expect(tester.errorOf('Cevabın'), 'Cevabını yaz.');
      await tester.enter('Cevabın', 'Evet');
      await tester.pump();
      expect(tester.errorOf('Cevabın'), isNull);

      await app.back(tester);
      expect(sheet, findsNothing);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('backend\'in alan hatası alanda yazar', (tester) async {
      final app = await openReply(tester);
      await tester.enter('Cevabın', 'Evet');
      app.fakeApi.error('VALIDATION_FAILED', status: 400, fields: {'text': 'Cevap uygunsuz.'});
      await tester.submit('Gönder');
      expect(tester.errorOf('Cevabın'), 'Cevap uygunsuz.');
      expect(tester.widget<SheetFrame>(sheet).error, isNull);
    });

    testWidgets('bağlantı koptuktan sonra cevap kalır ve yeniden gönderilir', (tester) async {
      final app = await openReply(tester);
      await tester.enter('Cevabın', 'Evet');
      app.fakeApi.offline();
      await tester.submit('Gönder');
      expect(inSheet('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
      expect(tester.textOf('Cevabın'), 'Evet');

      app.fakeApi.reply(201, replied(['Evet']));
      await tester.submit('Gönder');
      expect(sheet, findsNothing);
      expect(find.text('Evet'), findsOneWidget);
      // Yazıldığı için liste ayrıca yenilenmez.
      expect(app.fakeApi.paths, ['POST $replyPath', 'POST $replyPath']);
    });

    testWidgets('bağlantı koptuktan sonra kapatılırsa liste yenilenir', (tester) async {
      final app = await openReply(tester);
      await tester.enter('Cevabın', 'Evet');
      app.fakeApi.offline();
      await tester.submit('Gönder');
      app.fakeApi.reply(
        200,
        pitchReviewsJson([
          reviewJson(1),
          replied(['Evet']),
        ]),
      );
      await app.back(tester);
      expect(app.fakeApi.paths, ['POST $replyPath', 'GET $reviewsPath']);
      expect(find.text('Evet'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('istek sürerken pencere geri tuşuyla ve dışına dokununca kapanmaz', (tester) async {
      final app = await openReply(tester);
      await tester.enter('Cevabın', 'Evet');
      final held = app.fakeApi.hold();
      await tester.submit('Gönder', settle: false);
      expect(tester.isBusy('Gönder'), isTrue);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(10, 10));
      // İlk kare kapanmayı başlatırdı, ikincisi bitirirdi.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(sheet, findsOneWidget);
      held.reply(201, replied(['Evet']));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
    });

    group('FR-63: yorum kaldırıldıysa', () {
      Future<TestApp> sendRemoved(WidgetTester tester, void Function(FakeApi) refreshed) async {
        final app = await openReply(tester);
        await tester.enter('Cevabın', 'Evet');
        app.fakeApi.error('NOT_FOUND', status: 404);
        refreshed(app.fakeApi);
        await tester.submit('Gönder');
        expect(sheet, findsNothing);
        expect(app.fakeApi.paths, ['POST $replyPath', 'GET $reviewsPath']);
        return app;
      }

      testWidgets('pencere kapanır, kart kalkar ve nedeni yazar', (tester) async {
        await sendRemoved(tester, (api) => api.reply(200, pitchReviewsJson(reviews(1, 1))));
        expect(tester.comments, ['Yorum 1']);
        expect(stripText(removedText), findsOneWidget);
      });

      testWidgets('son yorumsa boş durum ve şerit görünür', (tester) async {
        await sendRemoved(tester, (api) => api.reply(200, pitchReviewsJson([])));
        expect(statusTitle(tester), 'Henüz yorum yok');
        expect(stripText(removedText), findsOneWidget);
      });

      testWidgets('saha da görünmüyorsa yalnız sahanın durumu görünür', (tester) async {
        await sendRemoved(tester, (api) => api.error('NOT_FOUND', status: 404));
        expect(statusTitle(tester), hiddenTitle);
        expect(find.byType(SnackBar), findsNothing);
      });
    });

    testWidgets('devam yüklenirken gönderilen cevap kaybolmaz, kalan sayfa yine gelir', (
      tester,
    ) async {
      final app = await openReviews(tester, pitchReviewsJson(reviews(1, 20), hasNext: true));
      final late = app.fakeApi.hold();
      for (var i = 0; i < 2; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -6000));
        await tester.pump(const Duration(seconds: 1));
      }
      expect(app.fakeApi.paths, ['GET $reviewsPath']);
      // Beklerken alttaki işaret hiç durmadığı için pumpAndSettle kullanılmaz.
      await tester.tap(find.text('Cevap yaz').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enter('Cevabın', 'Evet');
      app.fakeApi
        ..reply(
          201,
          reviewJson(20, {
            'replies': [replyJson(1, 'Evet')],
          }),
        )
        ..reply(200, pitchReviewsJson(reviews(21, 1), page: 1));
      await tester.submit('Gönder', settle: false);
      await tester.pump(const Duration(seconds: 1));
      late.reply(200, pitchReviewsJson(reviews(20, 2), page: 1));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Evet'), findsOneWidget);
      expect(find.text('Yorum 21'), findsOneWidget);
      expect(app.fakeApi.requests.last.query['page'], 1);
    });
  });
}
