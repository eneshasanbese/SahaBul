import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/complaint_flag.dart';
import 'package:sahabul/widgets/buttons/header_flag.dart';
import 'package:sahabul/widgets/cards/reply_tile.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/filled_icon.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/complaint_screens.dart';
import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/review_json.dart';
import '../../support/review_screens.dart' hide RequestLog;
import '../../support/search_screen.dart';
import '../../support/staff_screen.dart' show SentRequests;
import '../../support/test_app.dart';

void main() {
  const noReason = 'Bir neden seç.';
  const offlineText = 'Bağlantı kurulamadı. Yeniden dene.';
  const complainable = {'complainable': true};
  const complained = {'complained': true};

  /// 1. yorum cevapsızdır; 2. yorumun kimlikleri 5 ve 6 olan iki cevabı vardır. Hepsi
  /// şikâyet edilebilir.
  List<Map<String, dynamic>> complainableReviews() => [
    reviewJson(1, complainable),
    reviewJson(2, {
      ...complainable,
      'replies': [
        replyJson(5, 'Cevap 5', complainable: true),
        replyJson(6, 'Cevap 6', complainable: true),
      ],
    }),
  ];

  Future<TestApp> openComplainable(WidgetTester tester, {Visitor visitor = Visitor.player}) =>
      openReviews(tester, pitchReviewsJson(complainableReviews()), visitor: visitor);

  Finder flag(int index) => find.byType(ComplaintFlag).at(index);

  bool sheetOpen() => find.byType(SheetFrame).evaluate().isNotEmpty;

  Future<void> complain(WidgetTester tester, {String reason = 'Spam'}) async {
    await tester.choose(reason);
    await tester.submit(complainButton);
  }

  group('FR-62: yorumun ve cevabın bayrağı', () {
    testWidgets('yalnız iki alana göre çizilir', (tester) async {
      await openReviews(
        tester,
        pitchReviewsJson([
          reviewJson(1, complainable),
          reviewJson(2, complained),
          reviewJson(3, {
            'replies': [
              replyJson(5, 'Boş', complainable: true),
              replyJson(6, 'Dolu', complained: true, business: true),
              replyJson(7, 'Yok'),
            ],
          }),
        ]),
        // Sahip de olsa role değil, gelen alanlara bakılır.
        visitor: Visitor.owner,
      );
      expect(
        [for (final flag in tester.flags) (flag.label, flag.complained)],
        [
          ('Yorumu şikâyet et', false),
          ('Yorumu şikâyet et', true),
          ('Cevabı şikâyet et', false),
          ('Cevabı şikâyet et', true),
        ],
      );
      expect(tester.reviews.last.flag, isNull);
      final filled = find.descendant(
        of: find.byType(ComplaintFlag),
        matching: find.byType(FilledIcon),
      );
      expect(filled, findsNWidgets(2));
    });

    testWidgets('dolu bayrağa dokununca pencere açılmaz, ekran okuyucu "Şikâyet ettin" okur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openReviews(tester, pitchReviewsJson([reviewJson(1, complained)]));
      expect(
        tester.getSemantics(find.byType(ComplaintFlag)),
        isSemantics(label: 'Şikâyet ettin', isButton: false, hasTapAction: false),
      );
      await tester.tapFlag(find.byType(ComplaintFlag));
      expect(sheetOpen(), isFalse);
      semantics.dispose();
    });

    testWidgets('boş bayrağı ekran okuyucu düğme olarak okur', (tester) async {
      final semantics = tester.ensureSemantics();
      await openComplainable(tester);
      expect(
        tester.getSemantics(flag(0)),
        isSemantics(label: 'Yorumu şikâyet et', isButton: true, hasTapAction: true),
      );
      expect(tester.getSemantics(flag(2)), isSemantics(label: 'Cevabı şikâyet et'));
      semantics.dispose();
    });

    testWidgets('dokunma alanı 40 × 40\'tır, sol alt köşesi de çalışır', (tester) async {
      await openComplainable(tester);
      for (var index = 0; index < 4; index++) {
        final area = tester.getRect(flag(index));
        expect(area.size, const Size(40, 40));
        await tester.tapAt(area.bottomLeft + const Offset(2, -2));
        await tester.pumpAndSettle();
        expect(sheetOpen(), isTrue, reason: '$index. bayrak');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('yorumu daraltmaz, cevap en az 40 yüksekliktedir', (tester) async {
      final long = 'Uzun yorum ' * 20;
      await openReviews(
        tester,
        pitchReviewsJson([
          reviewJson(1, {'comment': long, ...complainable}),
          reviewJson(2, {'comment': long}),
          reviewJson(3, {
            'replies': [replyJson(5, 'Kısa', complainable: true)],
          }),
        ]),
      );
      final comments = find.text(long);
      expect(tester.getSize(comments.first), tester.getSize(comments.last));
      expect(tester.getSize(find.byType(ReplyTile)).height, greaterThanOrEqualTo(40));
      // Simge kartın sağ iç kenarına yaslanır.
      final card = tester.getRect(find.byType(ReviewCard).first);
      final icon = tester.getRect(find.descendant(of: flag(0), matching: find.byType(Icon)));
      expect(card.right - icon.right, 15);
    });
  });

  group('FR-62: şikâyet et penceresi', () {
    testWidgets('dört nedenle, hiçbiri seçilmeden açılır', (tester) async {
      await openComplainable(tester);
      await tester.tapFlag(flag(0));
      expect(tester.widget<SheetFrame>(find.byType(SheetFrame)).title, 'Şikâyet et');
      expect(find.text('Neden şikâyet ediyorsun?'), findsOneWidget);
      expect(tester.options, ['Hakaret', 'Spam', 'Yanıltıcı bilgi', 'Diğer']);
      expect(tester.selectedReason, isNull);
      expect(find.text('Yazmak istersen…'), findsOneWidget);
      expect(find.text('0/300'), findsOneWidget);
    });

    testWidgets('neden seçmeden istek gitmez; seçince hata kalkar, açıklama kırpılır', (
      tester,
    ) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      await tester.submit(complainButton);
      expect(find.text(noReason), findsOneWidget);
      expect(app.fakeApi.requests, isEmpty);

      await tester.choose('Hakaret');
      expect(find.text(noReason), findsNothing);
      expect(tester.selectedReason, 'Hakaret');

      await tester.enter(complaintDescription, '  Kaba. ');
      app.fakeApi.reply(204);
      await tester.submit(complainButton);
      expect(app.fakeApi.sentRequests, ['POST /api/reviews/1/complaints']);
      expect(app.fakeApi.requests.single.body, {'reason': 'INSULT', 'description': 'Kaba.'});
    });

    testWidgets('yalnız boşluk olan açıklama gönderilmez', (tester) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      await tester.enter(complaintDescription, '   ');
      app.fakeApi.reply(204);
      await complain(tester, reason: 'Diğer');
      expect(app.fakeApi.requests.single.body, {'reason': 'OTHER', 'description': null});
    });

    for (final (index, path, filled) in const [
      (0, '/api/reviews/1', [true, false, false, false]),
      // Ağaçta yorumun kendi bayrağı cevaplarınkinden sonradır.
      (3, '/api/reviews/2', [false, false, false, true]),
      (2, '/api/replies/6', [false, false, true, false]),
    ]) {
      testWidgets('$path: yalnız kendi bayrağı dolar, liste yeniden istenmez', (tester) async {
        final app = await openComplainable(tester);
        await tester.tapFlag(flag(index));
        app.fakeApi.reply(204);
        await complain(tester);
        expect(sheetOpen(), isFalse);
        expect(app.fakeApi.sentRequests, ['POST $path/complaints']);
        expect(tester.filledFlags, filled);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('bağlantı hatasında seçim ve açıklama kalır, yeniden gönderilir', (tester) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      await tester.enter(complaintDescription, 'Reklam');
      app.fakeApi.offline();
      await complain(tester);
      expect(find.text(offlineText), findsOneWidget);
      expect(tester.selectedReason, 'Spam');
      expect(tester.textOf(complaintDescription), 'Reklam');

      app.fakeApi.reply(204);
      await tester.submit(complainButton);
      expect(sheetOpen(), isFalse);
      // Gönderildiği için liste ayrıca yenilenmez.
      expect(app.fakeApi.requests, hasLength(2));
      expect(tester.filledFlags.first, isTrue);
    });

    testWidgets('backend\'in açıklama hatası alanda yazar, yazınca kalkar', (tester) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      app.fakeApi.error(
        'VALIDATION_FAILED',
        status: 400,
        fields: {'description': 'Açıklama en çok 300 karakter olabilir.'},
      );
      await complain(tester);
      expect(tester.errorOf(complaintDescription), 'Açıklama en çok 300 karakter olabilir.');
      expect(tester.widget<SheetFrame>(find.byType(SheetFrame)).error, isNull);
      await tester.enter(complaintDescription, 'Kısa');
      await tester.pump();
      expect(tester.errorOf(complaintDescription), isNull);
    });

    testWidgets('hatadan sonra kapatınca liste yenilenir', (tester) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      app.fakeApi.offline();
      await complain(tester);
      // Şikâyet kaydolmuş, cevabı gelmemişti.
      app.fakeApi.reply(200, pitchReviewsJson([reviewJson(1, complained)]));
      await app.back(tester);
      expect(app.fakeApi.sentRequests.last, 'GET $reviewsPath');
      expect(tester.filledFlags, [true]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('denemeden kapatınca liste yenilenmez', (tester) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      await tester.submit(complainButton);
      await app.back(tester);
      expect(sheetOpen(), isFalse);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('istek sürerken kapanmaz, seçim değişmez, ikinci istek gitmez', (tester) async {
      final app = await openComplainable(tester);
      await tester.tapFlag(flag(0));
      await tester.choose('Spam');
      final held = app.fakeApi.hold();
      await tester.submit(complainButton, settle: false);
      expect(tester.isBusy(complainButton), isTrue);

      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(10, 10));
      await tester.tap(find.text('Hakaret'));
      await tester.tap(tester.button(complainButton));
      // İlk kare kapanmayı başlatırdı, ikincisi bitirirdi.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(sheetOpen(), isTrue);
      expect(tester.selectedReason, 'Spam');
      expect(app.fakeApi.requests, hasLength(1));

      held.reply(204);
      await tester.pumpAndSettle();
      expect(sheetOpen(), isFalse);
    });

    group('FR-63: içerik kaldırıldıysa', () {
      const removedText = 'İçerik kaldırıldığı için şikâyet edilemez.';

      Future<TestApp> sendRemoved(WidgetTester tester, void Function(FakeApi) refreshed) async {
        final app = await openComplainable(tester);
        await tester.tapFlag(flag(0));
        app.fakeApi.error('NOT_FOUND', status: 404);
        refreshed(app.fakeApi);
        await complain(tester);
        expect(sheetOpen(), isFalse);
        expect(app.fakeApi.sentRequests, ['POST /api/reviews/1/complaints', 'GET $reviewsPath']);
        return app;
      }

      testWidgets('pencere kapanır, kart kalkar ve şerit çıkar', (tester) async {
        await sendRemoved(
          tester,
          (api) => api.reply(200, pitchReviewsJson([complainableReviews().last])),
        );
        expect(tester.comments, ['Yorum 2']);
        expect(stripText(removedText), findsOneWidget);
      });

      testWidgets('saha da görünmüyorsa şerit çıkmaz', (tester) async {
        await sendRemoved(tester, (api) => api.error('NOT_FOUND', status: 404));
        expect(
          tester.widget<StatusView>(find.byType(StatusView)).title,
          'Saha şu an yayında değil',
        );
        expect(find.byType(SnackBar), findsNothing);
      });
    });

    testWidgets('FR-70: sahibi askıdaki çalışan askı görünümünü görür, şerit çıkmaz', (
      tester,
    ) async {
      final app = await openComplainable(tester, visitor: Visitor.employee);
      await tester.tapFlag(flag(0));
      app.fakeApi
        ..error('OWNER_SUSPENDED', status: 403)
        ..error('OWNER_SUSPENDED', status: 403);
      await complain(tester);
      expect(sheetOpen(), isFalse);
      expect(
        tester.widget<StatusView>(find.byType(StatusView)).title,
        'İşletme sahibinin hesabı askıda',
      );
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('FR-62: ilanın bayrağı', () {
    final headerFlag = find.byType(HeaderFlag);

    testWidgets('iki alan da false ise yoktur', (tester) async {
      await openAd(tester, ownAdJson());
      expect(headerFlag, findsNothing);
    });

    testWidgets('kaldırılmış ilanda alanlar false ise yoktur', (tester) async {
      await openAd(
        tester,
        requestedAdJson('DROPPED', ad: {'status': 'CLOSED', 'complainable': false}),
      );
      expect(headerFlag, findsNothing);
    });

    testWidgets('şikâyet etmiş kişide doludur, dokunulmaz', (tester) async {
      await openAd(tester, adDetailJson({'complainable': false, 'complained': true}));
      expect(find.byType(FilledIcon), findsOneWidget);
      await tester.tapFlag(headerFlag);
      expect(sheetOpen(), isFalse);
    });

    testWidgets('yerindedir ve ekran okuyucu okur', (tester) async {
      final semantics = tester.ensureSemantics();
      await openAd(tester, adDetailJson());
      expect(tester.getSize(headerFlag), const Size(40, 40));
      final icon = tester.getRect(find.descendant(of: headerFlag, matching: find.byType(Icon)));
      expect((icon.width, 360 - icon.right), (22, 16));
      expect(
        tester.getSemantics(headerFlag),
        isSemantics(label: 'İlanı şikâyet et', isButton: true),
      );
      semantics.dispose();
    });

    testWidgets('gönderilince dolar; ilan yeniden istenmez, seçilen satıra istek gönderilir', (
      tester,
    ) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Forvet');
      await tester.pumpAndSettle();
      await tester.tapFlag(headerFlag);
      app.fakeApi.reply(204);
      await complain(tester, reason: 'Yanıltıcı bilgi');
      expect(sheetOpen(), isFalse);
      expect(app.fakeApi.sentRequests, ['POST $adPath/complaints']);
      expect(app.fakeApi.requests.single.body, {'reason': 'MISLEADING', 'description': null});
      expect(tester.widget<HeaderFlag>(headerFlag).complained, isTrue);
      expect(tester.selectedRow, 'Forvet · İyi');

      app.fakeApi.reply(
        200,
        requestedAdJson('PENDING', ad: {'complainable': false, 'complained': true}),
      );
      await tester.submit('İstek gönder');
      expect(app.fakeApi.sentRequests.last, 'POST $sendPath');
      expect(app.fakeApi.requests.last.body, {'positionId': 21});
    });

    testWidgets('hatadan sonra kapatınca ilan yenilenir', (tester) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapFlag(headerFlag);
      app.fakeApi.offline();
      await complain(tester);
      app.fakeApi.reply(200, adDetailJson({'complainable': false, 'complained': true}));
      await app.back(tester);
      expect(app.fakeApi.sentRequests.last, 'GET $adPath');
      expect(tester.widget<HeaderFlag>(headerFlag).complained, isTrue);
      expect(find.byType(SnackBar), findsNothing);
    });

    group('FR-63: kaldırılmışsa', () {
      const removedText = 'İlan kaldırıldığı için şikâyet edilemez.';

      testWidgets('isteği olan oyuncuda ilan yenilenir ve şerit çıkar', (tester) async {
        final app = await openAd(tester, requestedAdJson('PENDING'));
        await tester.tapFlag(headerFlag);
        app.fakeApi
          ..error('NOT_FOUND', status: 404)
          ..reply(200, requestedAdJson('DROPPED', ad: {'status': 'CLOSED', 'complainable': false}));
        await complain(tester);
        expect(sheetOpen(), isFalse);
        expect(tester.tags.single.$1, 'Sona erdi');
        expect(headerFlag, findsNothing);
        expect(stripText(removedText), findsOneWidget);
      });

      testWidgets('isteği olmayanda "Bu ilan artık yok" görünür, şerit çıkmaz', (tester) async {
        final app = await openAd(tester, adDetailJson());
        await tester.tapFlag(headerFlag);
        app.fakeApi
          ..error('NOT_FOUND', status: 404)
          ..error('NOT_FOUND', status: 404);
        await complain(tester);
        expect(tester.widget<StatusView>(find.byType(StatusView)).title, 'Bu ilan artık yok');
        expect(headerFlag, findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });
    });
  });
}
