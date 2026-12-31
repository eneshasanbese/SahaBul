import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/buttons/complaint_flag.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/player_ad_card.dart';
import 'package:sahabul/widgets/cards/quote_box.dart';
import 'package:sahabul/widgets/cards/reply_tile.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/text/note_text.dart';
import 'package:sahabul/widgets/text/section_title.dart';

import '../../support/business_json.dart';
import '../../support/complaint_json.dart';
import '../../support/complaint_screens.dart';
import '../../support/form_tester.dart';
import '../../support/review_json.dart';
import '../../support/test_app.dart';

const _removeReview = 'Yorumu kaldır';
const _offline = 'Bağlantı kurulamadı. Yeniden dene.';
const _alreadyResolved = 'Bu şikâyet zaten sonuçlanmış.';
const _reviewEffect = 'Yorum ve altındaki cevaplar artık görünmez, puanı ortalamadan çıkar.';
const _openAdEffect =
    'İlan kapanır ve cevap bekleyen istekler düşer. Kabul edilmiş oyuncular maça katılmaya '
    'devam eder.';
const _closedAdEffect =
    'İlan zaten kapalı. Kaldırınca ilan sahibi, ilanın yönetici tarafından kaldırıldığını görür.';
const _final = 'Bu işlem geri alınamaz.';

/// Şikâyet penceresi, ret ve kaldırma (FR-63).
void main() {
  /// Bekleyen üç şikâyet listelenir, 1. şikâyet [detail] ile açılır.
  Future<TestApp> openFirst(
    WidgetTester tester, [
    Map<String, dynamic>? detail,
    Map<String, dynamic> card = const {},
  ]) async {
    final app = await openComplaints(tester, [
      complaintJson(1, card),
      complaintJson(2),
      complaintJson(3),
    ], badge: 3);
    app.fakeApi.reply(200, detail ?? complaintDetailJson(1));
    await tester.openComplaint(1);
    app.fakeApi.requests.clear();
    return app;
  }

  List<String> notes(WidgetTester tester) => [
    for (final note in tester.widgetList<NoteText>(tester.inSheet(find.byType(NoteText))))
      note.text,
  ];

  String sectionTitle(WidgetTester tester) =>
      tester.widget<SectionTitle>(tester.inSheet(find.byType(SectionTitle))).text;

  group('şikâyetin ayrıntısı', () {
    testWidgets('pencere cevap gelmeden başlığıyla açılır, hatada "Yeniden dene" doldurur', (
      tester,
    ) async {
      final app = await openComplaints(tester, [
        complaintJson(1, {'type': 'REPLY'}),
      ]);
      final held = app.fakeApi.hold();
      await tester.tap(tester.complaintCard(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(app.fakeApi.sent, ['GET $complaintsPath/1']);
      expect(tester.sheetTitle, 'Cevap şikâyeti');
      expect(tester.inSheet(find.byType(SmallSpinner)), findsOneWidget);
      expect(tester.decision(rejectButton), findsNothing);

      held.offline();
      await tester.pumpAndSettle();
      expect(tester.decision(rejectButton), findsNothing);
      app.fakeApi.reply(200, replyComplaintJson(1));
      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(tester.decision(rejectButton), findsOneWidget);

      // Bakıp kapatmak listeyi yenilemez.
      app.fakeApi.requests.clear();
      await app.back(tester);
      expect(tester.sheetOpen, isFalse);
      expect(app.fakeApi.requests, isEmpty);
      expect(tester.complaintIds, [1]);
    });

    testWidgets('yorum: bilgiler, cevapsız ve bayraksız kart, saha adı', (tester) async {
      await openFirst(
        tester,
        complaintDetailJson(1, {
          'reporterName': 'Örnek Oyuncu',
          'createdAt': '2026-12-21T21:30:00Z',
          'review': reviewJson(12, {'complainable': true}),
        }),
      );
      expect(tester.sheetTitle, 'Yorum şikâyeti');
      expect(tester.sheetInfo, [('Neden', 'Hakaret'), ('Şikâyet eden', 'Örnek Oyuncu, 22 Aralık')]);
      expect(sectionTitle(tester), 'Şikâyet edilen yorum');
      expect(tester.inSheet(find.byType(ReviewCard)), findsOneWidget);
      expect(tester.inSheet(find.text('Yorum 12')), findsOneWidget);
      expect(find.byType(ComplaintFlag), findsNothing);
      expect(notes(tester), ['Merkez Halı Saha · A Sahası']);
      expect(tester.inSheet(find.byType(InfoBox)), findsNothing);
      expect(tester.inSheet(find.byType(StatusTag)), findsNothing);
      expect(tester.canDecide(rejectButton), isTrue);
      expect(tester.canDecide(_removeReview), isTrue);
    });

    testWidgets('cevap: kendi kartı, altında yazıldığı yorum', (tester) async {
      await openFirst(
        tester,
        replyComplaintJson(1, {'reason': 'OTHER', 'description': 'Kaba bir cevap.'}),
        {'type': 'REPLY'},
      );
      expect(tester.sheetTitle, 'Cevap şikâyeti');
      expect(tester.sheetInfo, [
        ('Neden', 'Diğer'),
        ('Açıklama', 'Kaba bir cevap.'),
        ('Şikâyet eden', 'Şikâyetçi 1, 22 Aralık'),
      ]);
      expect(sectionTitle(tester), 'Şikâyet edilen cevap');
      final reply = tester.widget<ReplyTile>(tester.inSheet(find.byType(ReplyTile))).reply;
      expect(
        (reply.name, reply.text, reply.isBusiness),
        ('Merkez Halı Saha', 'Teşekkür ederiz.', true),
      );
      expect(notes(tester), ['Şu yoruma yazıldı:', 'Merkez Halı Saha · A Sahası']);
      final quote = tester.widget<QuoteBox>(tester.inSheet(find.byType(QuoteBox)));
      expect((quote.name, quote.text), ('Oyuncu 12', 'Yorum 12'));
      expect(find.byType(ComplaintFlag), findsNothing);
      expect(tester.decision('Cevabı kaldır'), findsOneWidget);
    });

    testWidgets('ilan: dokunulmayan kart, ilanı açan ve notu', (tester) async {
      await openFirst(tester, adComplaintJson(1, note: 'Yelek var.'), {'type': 'AD'});
      expect(tester.sheetTitle, 'İlan şikâyeti');
      expect(sectionTitle(tester), 'Şikâyet edilen ilan');
      final card = tester.widget<PlayerAdCard>(tester.inSheet(find.byType(PlayerAdCard)));
      expect(card.onTap, isNull);
      expect(tester.sheetInfo.skip(2), [('İlanı açan', 'Örnek Sahip'), ('Not', 'Yelek var.')]);
      expect(tester.decision('İlanı kaldır'), findsOneWidget);
    });

    testWidgets('notsuz ilanda not satırı yoktur', (tester) async {
      await openFirst(tester, adComplaintJson(1), {'type': 'AD'});
      expect(tester.sheetInfo.last, ('İlanı açan', 'Örnek Sahip'));
    });

    for (final (detail, text) in [
      (
        complaintDetailJson(1, {'otherPendingCount': 1204, 'replyPendingCount': 2}),
        'Bu yorum için 1.204 şikâyet daha bekliyor.',
      ),
      (replyComplaintJson(1, {'otherPendingCount': 1}), 'Bu cevap için 1 şikâyet daha bekliyor.'),
      (
        adComplaintJson(1, changes: {'otherPendingCount': 2}),
        'Bu ilan için 2 şikâyet daha bekliyor.',
      ),
    ]) {
      testWidgets('bekleyen başka şikâyet varsa: $text', (tester) async {
        await openFirst(tester, detail);
        expect(tester.widget<InfoBox>(tester.inSheet(find.byType(InfoBox))).text, text);
      });
    }

    for (final (result, tag) in [
      ('CONTENT_REMOVED', 'İçerik kaldırıldı'),
      ('REJECTED', 'Reddedildi'),
    ]) {
      testWidgets('sonuçlanan şikâyette ($tag) etiket ve tarih vardır, düğme yoktur', (
        tester,
      ) async {
        final resolved = resolvedAs(result);
        final app = await openComplaints(tester, []);
        app.fakeApi.reply(200, pageJson([complaintJson(1, resolved)]));
        await tester.tap(find.text('Sonuçlanan'));
        await tester.pumpAndSettle();
        app.fakeApi.reply(200, complaintDetailJson(1, {...resolved, 'otherPendingCount': 2}));
        await tester.openComplaint(1);
        expect(tester.widget<StatusTag>(tester.inSheet(find.byType(StatusTag))).text, tag);
        expect(tester.sheetInfo.last, ('Sonuçlandı', '24 Aralık'));
        expect(tester.inSheet(find.byType(InfoBox)), findsNothing);
        expect(tester.decision(rejectButton), findsNothing);
        expect(tester.decision(_removeReview), findsNothing);

        app.fakeApi.requests.clear();
        await app.back(tester);
        expect(app.fakeApi.requests, isEmpty);
        expect(tester.complaintIds, [1]);
      });
    }

    testWidgets('bu arada sonuçlanmışsa kapatınca kart şeritsiz kalkar', (tester) async {
      final app = await openFirst(tester, complaintDetailJson(1, resolvedAs('REJECTED')));
      expect(tester.decision(rejectButton), findsNothing);
      app.fakeApi.reply(200, pageJson([complaintJson(2), complaintJson(3)]));
      await app.back(tester);
      expect(tester.sheetOpen, isFalse);
      expect(tester.complaintIds, [2, 3]);
      expect(app.fakeApi.sent, ['GET $complaintsPath']);
      expect(app.fakeApi.badgeRequests, 1);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('ret', () {
    testWidgets('onaysızdır; kart liste cevabını beklemeden kalkar, rozet yenilenir', (
      tester,
    ) async {
      final app = await openFirst(tester);
      app.fakeApi
        ..when('GET', complaintsCountPath, 200, {'count': 2})
        ..reply(204);
      final list = app.fakeApi.hold();
      await tester.tapDecision(rejectButton);
      expect(tester.sheetOpen, isFalse);
      expect(app.fakeApi.sent, ['POST $complaintsPath/1/reject', 'GET $complaintsPath']);
      expect(tester.complaintIds, [2, 3]);
      expect(stripText('Şikâyet reddedildi.'), findsOneWidget);
      expect(app.fakeApi.badgeRequests, 1);

      list.reply(200, pageJson([complaintJson(2), complaintJson(3)]));
      await tester.pumpAndSettle();
      expect(tester.complaintIds, [2, 3]);
      expect(tester.filterNote, '2 bekleyen şikâyet');
      expect(app.fakeApi.sent, hasLength(2));
    });

    testWidgets('sürerken iki düğme de pasiftir, pencere kapanmaz', (tester) async {
      final app = await openFirst(tester);
      final held = app.fakeApi.hold();
      await tester.tapDecision(rejectButton, settle: false);
      expect(tester.canDecide(rejectButton), isFalse);
      expect(tester.canDecide(_removeReview), isFalse);

      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.sheetOpen, isTrue);
      expect(app.fakeApi.sent, hasLength(1));

      held.reply(204);
      app.fakeApi.reply(200, pageJson([]));
      await tester.pumpAndSettle();
      expect(tester.sheetOpen, isFalse);
    });

    testWidgets('hatada pencere açık kalır; kapatınca liste ve rozet yenilenir', (tester) async {
      final app = await openFirst(tester);
      app.fakeApi.offline();
      await tester.tapDecision(rejectButton);
      expect(find.text(_offline), findsOneWidget);
      expect(tester.canDecide(rejectButton), isTrue);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson([complaintJson(3)]));
      await app.back(tester);
      expect(tester.sheetOpen, isFalse);
      expect(app.fakeApi.sent, ['GET $complaintsPath']);
      expect(app.fakeApi.badgeRequests, 1);
      expect(tester.complaintIds, [3]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('zaten sonuçlanmışsa kart kalkar ve söylenir', (tester) async {
      final app = await openFirst(tester);
      app.fakeApi
        ..error('COMPLAINT_ALREADY_RESOLVED', status: 409)
        ..reply(200, pageJson([complaintJson(2), complaintJson(3)]));
      await tester.tapDecision(rejectButton);
      expect(tester.sheetOpen, isFalse);
      expect(tester.complaintIds, [2, 3]);
      expect(stripText(_alreadyResolved), findsOneWidget);
      expect(app.fakeApi.badgeRequests, 1);
    });
  });

  group('kaldırma', () {
    for (final (name, detail, button, title, text, closed, message) in [
      (
        'tek şikâyetli yorum',
        complaintDetailJson(1),
        _removeReview,
        'Yorum kaldırılsın mı?',
        '$_reviewEffect $_final',
        [1],
        'Yorum kaldırıldı.',
      ),
      (
        '2 şikâyetli yorum',
        complaintDetailJson(1, {'otherPendingCount': 1}),
        _removeReview,
        'Yorum kaldırılsın mı?',
        '$_reviewEffect Yorumun bekleyen 2 şikâyeti birlikte kapanır. $_final',
        [1, 2],
        'Yorum kaldırıldı, 2 şikâyet kapandı.',
      ),
      (
        'cevaplarıyla 3 şikâyetli yorum',
        complaintDetailJson(1, {'otherPendingCount': 1, 'replyPendingCount': 1}),
        _removeReview,
        'Yorum kaldırılsın mı?',
        '$_reviewEffect Yorumun ve cevaplarının bekleyen 3 şikâyeti birlikte kapanır. $_final',
        [1, 2, 3],
        'Yorum kaldırıldı, 3 şikâyet kapandı.',
      ),
      (
        'yalnız cevabı da şikâyetli yorum',
        complaintDetailJson(1, {'replyPendingCount': 1}),
        _removeReview,
        'Yorum kaldırılsın mı?',
        '$_reviewEffect Yorumun ve cevaplarının bekleyen 2 şikâyeti birlikte kapanır. $_final',
        [1, 3],
        'Yorum kaldırıldı, 2 şikâyet kapandı.',
      ),
      (
        'cevap',
        replyComplaintJson(1, {'otherPendingCount': 1}),
        'Cevabı kaldır',
        'Cevap kaldırılsın mı?',
        'Cevap artık görünmez. Yorum ve diğer cevaplar kalır. '
            'Cevabın bekleyen 2 şikâyeti birlikte kapanır. $_final',
        [1],
        'Cevap kaldırıldı.',
      ),
      (
        'açık ilan',
        adComplaintJson(1),
        'İlanı kaldır',
        'İlan kaldırılsın mı?',
        '$_openAdEffect $_final',
        [1],
        'İlan kaldırıldı.',
      ),
      (
        'kapalı ilan',
        adComplaintJson(1, status: 'CLOSED'),
        'İlanı kaldır',
        'İlan kaldırılsın mı?',
        '$_closedAdEffect $_final',
        [1],
        'İlan kaldırıldı.',
      ),
      (
        '2 şikâyetli kapalı ilan',
        adComplaintJson(1, status: 'CLOSED', changes: {'otherPendingCount': 1}),
        'İlanı kaldır',
        'İlan kaldırılsın mı?',
        '$_closedAdEffect İlanın bekleyen 2 şikâyeti birlikte kapanır. $_final',
        [1, 2],
        'İlan kaldırıldı, 2 şikâyet kapandı.',
      ),
    ]) {
      testWidgets('$name: onayı, isteği ve şeridi', (tester) async {
        final app = await openFirst(tester, detail);
        await tester.tapDecision(button);
        expect(app.fakeApi.requests, isEmpty);
        expect(tester.sheet, findsOneWidget);
        expect(tester.sheetTitle, title);
        expect(tester.inSheet(find.text(text, findRichText: true)), findsOneWidget);
        expect(tester.widget<PrimaryButton>(tester.button(button)).danger, isTrue);

        final left = [
          for (final id in [1, 2, 3])
            if (!closed.contains(id)) id,
        ];
        app.fakeApi.reply(200, {'closedComplaintIds': closed});
        final list = app.fakeApi.hold();
        await tester.submit(button);
        expect(tester.sheetOpen, isFalse);
        expect(app.fakeApi.sent, ['POST $complaintsPath/1/remove-content', 'GET $complaintsPath']);
        expect(tester.complaintIds, left);
        expect(stripText(message), findsOneWidget);
        expect(app.fakeApi.badgeRequests, 1);

        list.reply(200, pageJson([for (final id in left) complaintJson(id)]));
        await tester.pumpAndSettle();
        expect(app.fakeApi.sent, hasLength(2));
      });
    }

    testWidgets('"Vazgeç" ve geri istek göndermez', (tester) async {
      final app = await openFirst(tester);
      await tester.tapDecision(_removeReview);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(tester.sheetOpen, isFalse);

      app.fakeApi.reply(200, complaintDetailJson(1));
      await tester.openComplaint(1);
      app.fakeApi.requests.clear();
      await tester.tapDecision(_removeReview);
      await app.back(tester);
      expect(tester.sheetOpen, isFalse);
      expect(app.fakeApi.requests, isEmpty);
      expect(tester.complaintIds, [1, 2, 3]);
    });

    testWidgets('hatada pencere açık kalır; kapatınca liste ve rozet yenilenir', (tester) async {
      final app = await openFirst(tester);
      await tester.tapDecision(_removeReview);
      app.fakeApi.offline();
      await tester.submit(_removeReview);
      expect(find.text(_offline), findsOneWidget);
      expect(tester.widget<SheetFrame>(tester.sheet).title, 'Yorum kaldırılsın mı?');

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson([complaintJson(2)]));
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, ['GET $complaintsPath']);
      expect(app.fakeApi.badgeRequests, 1);
      expect(tester.complaintIds, [2]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('önce ret hata aldıysa vazgeçince de liste ve rozet yenilenir', (tester) async {
      final app = await openFirst(tester);
      app.fakeApi.offline();
      await tester.tapDecision(rejectButton);
      await tester.tapDecision(_removeReview);
      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson([complaintJson(2)]));
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, ['GET $complaintsPath']);
      expect(app.fakeApi.badgeRequests, 1);
    });

    testWidgets('zaten sonuçlanmışsa kart kalkar ve söylenir', (tester) async {
      final app = await openFirst(tester);
      await tester.tapDecision(_removeReview);
      app.fakeApi
        ..error('COMPLAINT_ALREADY_RESOLVED', status: 409)
        ..reply(200, pageJson([complaintJson(2), complaintJson(3)]));
      await tester.submit(_removeReview);
      expect(tester.sheetOpen, isFalse);
      expect(tester.complaintIds, [2, 3]);
      expect(stripText(_alreadyResolved), findsOneWidget);
      expect(app.fakeApi.badgeRequests, 1);
    });
  });
}
