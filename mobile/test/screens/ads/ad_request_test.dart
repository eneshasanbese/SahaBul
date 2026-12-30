import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/phone_link.dart';
import 'package:sahabul/widgets/buttons/icon_tap.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/status_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';

const _withdraw = 'İsteği geri çek';
const _leave = 'Katılımdan vazgeç';
const _requestPath = '/api/join-requests/6';

/// Gönderilmiş istek (docs/05 Ekran 14).
void main() {
  String statusText(WidgetTester tester) => tester.widget<StatusCard>(find.byType(StatusCard)).text;

  /// İkisi de açılmış pencerede aynı yazıyı taşır; düğme pencerededir.
  Future<void> openSheet(WidgetTester tester, String row) async {
    await tester.tapRow(row);
    expect(find.byType(SheetFrame), findsOneWidget);
  }

  group('FR-51, 53, 54: isteğin durumu', () {
    for (final (name, status, request, ad, tag, text, rows, notes) in [
      (
        'cevap bekliyor',
        'PENDING',
        <String, dynamic>{},
        <String, dynamic>{},
        ('Cevap bekliyor', StatusTone.neutral),
        "Forvet · İyi satırı için 24 Aralık'ta gönderdin.",
        [_withdraw],
        <String>[],
      ),
      (
        'kabul edildi',
        'ACCEPTED',
        <String, dynamic>{},
        <String, dynamic>{},
        ('Kabul edildi', StatusTone.positive),
        'Forvet · İyi olarak maça katılıyorsun.',
        [_leave],
        ['Maça 1 saat kalana kadar vazgeçebilirsin.'],
      ),
      (
        'son 1 saat',
        'ACCEPTED',
        <String, dynamic>{},
        {'lastHour': true},
        ('Kabul edildi', StatusTone.positive),
        'Forvet · İyi olarak maça katılıyorsun.',
        <String>[],
        ['Maça 1 saatten az kaldığı için vazgeçemezsin.'],
      ),
      (
        'maç sürüyor',
        'ACCEPTED',
        <String, dynamic>{},
        {'lastHour': true, 'started': true, 'status': 'CLOSED'},
        ('Kabul edildi', StatusTone.positive),
        'Forvet · İyi olarak maça katılıyorsun.',
        <String>[],
        ['Maç oynanıyor, artık vazgeçemezsin.'],
      ),
      (
        'maç bitti',
        'ACCEPTED',
        <String, dynamic>{},
        {'lastHour': true, 'started': true, 'ended': true, 'status': 'CLOSED'},
        ('Kabul edildi', StatusTone.positive),
        'Forvet · İyi olarak maça katıldın.',
        <String>[],
        <String>[],
      ),
      (
        'rezervasyon iptal edildi',
        'ACCEPTED',
        {'matchCancelled': true},
        {'status': 'CLOSED'},
        ('Maç iptal edildi', StatusTone.negative),
        'Rezervasyon iptal edildiği için ilan kapandı.',
        <String>[],
        <String>[],
      ),
      (
        'iptal edilen maçın saati geçti',
        'ACCEPTED',
        {'matchCancelled': true},
        {'lastHour': true, 'started': true, 'ended': true, 'status': 'CLOSED'},
        ('Maç iptal edildi', StatusTone.negative),
        'Rezervasyon iptal edildiği için ilan kapandı.',
        <String>[],
        <String>[],
      ),
      for (final (status, tag) in const [
        ('REJECTED', ('Reddedildi', StatusTone.negative)),
        ('REMOVED', ('Çıkarıldın', StatusTone.negative)),
        ('WITHDRAWN', ('Geri çektin', StatusTone.neutral)),
        ('LEFT', ('Vazgeçtin', StatusTone.neutral)),
        ('DROPPED', ('Sona erdi', StatusTone.neutral)),
      ])
        (
          status,
          status,
          <String, dynamic>{},
          <String, dynamic>{},
          tag,
          'Bu ilana yeniden istek gönderemezsin.',
          <String>[],
          <String>[],
        ),
    ]) {
      testWidgets(name, (tester) async {
        await openAd(tester, requestedAdJson(status, request: request, ad: ad));
        final accepted = status == 'ACCEPTED';
        expect(tester.sections, ['Aranan oyuncular', 'İsteğin', if (accepted) 'İlan sahibi']);
        expect(tester.status, tag);
        expect(statusText(tester), text);
        expect(tester.rows, rows);
        expect(tester.notes, notes);
        expect(tester.people, [if (accepted) ('Örnek Sahip', '+90 555 000 00 09')]);
        expect(tester.hasRings, isFalse);
        expect(tester.infoBoxes, isEmpty);
      });
    }

    testWidgets('gönderme günü Türkiye saatiyle ve doğru ekle yazar', (tester) async {
      await openAd(
        tester,
        requestedAdJson('PENDING', request: {'createdAt': '2025-12-31T22:00:00Z'}),
      );
      expect(statusText(tester), "Forvet · İyi satırı için 1 Ocak'ta gönderdin.");
      expect(tester.widget<AppRow>(find.byType(AppRow)).kind, AppRowKind.danger);
    });
  });

  testWidgets('FR-53: telefon simgesi arama uygulamasını açar, açılamazsa şerit çıkar', (
    tester,
  ) async {
    final launch = PhoneLink.launch;
    addTearDown(() => PhoneLink.launch = launch);
    final opened = <Uri>[];
    var works = true;
    PhoneLink.launch = (url) async {
      opened.add(url);
      return works;
    };
    await openAd(tester, requestedAdJson('ACCEPTED'));
    final call = find.byWidgetPredicate((widget) => widget is IconTap && widget.label == 'Ara');
    await tester.tap(call);
    await tester.pumpAndSettle();
    expect('${opened.single}', 'tel:+905550000009');
    expect(find.byType(SnackBar), findsNothing);

    works = false;
    await tester.tap(call);
    await tester.pumpAndSettle();
    expect(stripText('Arama uygulaması açılamadı.'), findsOneWidget);
  });

  group('FR-51: isteği geri çekme', () {
    testWidgets('onay ister, "Vazgeç" istek göndermez ve ilanı yenilemez', (tester) async {
      final app = await openAd(tester, requestedAdJson('PENDING'));
      await openSheet(tester, _withdraw);
      expect(find.text('İstek geri çekilsin mi?'), findsOneWidget);
      expect(find.text('Bu ilana yeniden istek gönderemezsin.'), findsOneWidget);
      await tester.tapText('Vazgeç');
      expect(find.byType(SheetFrame), findsNothing);
      expect(app.fakeApi.requests, isEmpty);

      await openSheet(tester, _withdraw);
      app.fakeApi.reply(200, requestedAdJson('WITHDRAWN'));
      await tester.submit(_withdraw);
      expect(app.fakeApi.sent, ['POST $_requestPath/withdraw']);
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.status.$1, 'Geri çektin');
    });

    testWidgets('bu sırada kabul edildiyse pencere yazısız kapanır, yeni durum görünür', (
      tester,
    ) async {
      final app = await openAd(tester, requestedAdJson('PENDING'));
      await openSheet(tester, _withdraw);
      app.fakeApi.error('JOIN_REQUEST_CHANGED', status: 409);
      app.fakeApi.reply(200, requestedAdJson('ACCEPTED'));
      await tester.submit(_withdraw);
      expect(app.fakeApi.sent, ['POST $_requestPath/withdraw', 'GET $adPath']);
      expect(find.byType(SheetFrame), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.status.$1, 'Kabul edildi');
    });

    testWidgets('bağlantı hatasından sonra kapatılırsa ilan yenilenir', (tester) async {
      final app = await openAd(tester, requestedAdJson('PENDING'));
      await openSheet(tester, _withdraw);
      app.fakeApi.offline();
      await tester.submit(_withdraw);
      expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
      expect(app.fakeApi.sent, hasLength(1));

      app.fakeApi.reply(200, requestedAdJson('WITHDRAWN'));
      await tester.tapText('Vazgeç');
      expect(app.fakeApi.sent.last, 'GET $adPath');
      expect(tester.status.$1, 'Geri çektin');
    });

    testWidgets('hatadan sonra başarılı olursa ilan yeniden istenmez', (tester) async {
      final app = await openAd(tester, requestedAdJson('PENDING'));
      await openSheet(tester, _withdraw);
      app.fakeApi.offline();
      await tester.submit(_withdraw);
      app.fakeApi.reply(200, requestedAdJson('WITHDRAWN'));
      await tester.submit(_withdraw);
      expect(app.fakeApi.sent, List.filled(2, 'POST $_requestPath/withdraw'));
    });

    testWidgets('yeni durum okunamazsa pencere hatayla açık kalır', (tester) async {
      final app = await openAd(tester, requestedAdJson('PENDING'));
      await openSheet(tester, _withdraw);
      app.fakeApi.error('JOIN_REQUEST_CHANGED', status: 409);
      app.fakeApi.offline();
      await tester.submit(_withdraw);
      expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
    });
  });

  group('FR-54: katılımdan vazgeçme', () {
    testWidgets('onaylanınca vazgeçer, telefon kalkar', (tester) async {
      final app = await openAd(tester, requestedAdJson('ACCEPTED'));
      await openSheet(tester, _leave);
      expect(find.text('Katılımdan vazgeçilsin mi?'), findsOneWidget);
      expect(
        find.text(
          'Yerin boşalır ve ilan sahibine bildirim gider. Bu ilana yeniden istek gönderemezsin.',
        ),
        findsOneWidget,
      );
      expect(find.text('Katılmaya devam et'), findsOneWidget);
      app.fakeApi.reply(200, requestedAdJson('LEFT'));
      await tester.submit(_leave);
      expect(app.fakeApi.sent, ['POST $_requestPath/leave']);
      expect(tester.status.$1, 'Vazgeçtin');
      expect(tester.people, isEmpty);
    });

    testWidgets('son 1 saate girildiyse yazısı pencerede kalır, kapatınca ilan yenilenir', (
      tester,
    ) async {
      final app = await openAd(tester, requestedAdJson('ACCEPTED'));
      await openSheet(tester, _leave);
      app.fakeApi.error('LAST_HOUR');
      await tester.submit(_leave);
      expect(find.text('Maça 1 saatten az kaldığı için vazgeçemezsin.'), findsOneWidget);
      expect(find.byType(SheetFrame), findsOneWidget);

      app.fakeApi.reply(200, requestedAdJson('ACCEPTED', ad: {'lastHour': true}));
      await tester.tapText('Katılmaya devam et');
      expect(app.fakeApi.sent, ['POST $_requestPath/leave', 'GET $adPath']);
      expect(tester.rows, isEmpty);
      expect(tester.notes, ['Maça 1 saatten az kaldığı için vazgeçemezsin.']);
    });

    for (final (code, answer, tag) in [
      (
        'BOOKING_ALREADY_CANCELLED',
        requestedAdJson('ACCEPTED', request: {'matchCancelled': true}, ad: {'status': 'CLOSED'}),
        'Maç iptal edildi',
      ),
      ('JOIN_REQUEST_CHANGED', requestedAdJson('REMOVED'), 'Çıkarıldın'),
    ]) {
      testWidgets('$code penceresiz ve yazısız yeni durumu gösterir', (tester) async {
        final app = await openAd(tester, requestedAdJson('ACCEPTED'));
        await openSheet(tester, _leave);
        app.fakeApi.error(code, status: 409);
        app.fakeApi.reply(200, answer);
        await tester.submit(_leave);
        expect(find.byType(SheetFrame), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(tester.status.$1, tag);
        expect(app.fakeApi.sent, ['POST $_requestPath/leave', 'GET $adPath']);
      });
    }

    testWidgets('işlem sürerken ekran kapanırsa hata oluşmaz', (tester) async {
      final app = await openAd(tester, requestedAdJson('ACCEPTED'));
      await openSheet(tester, _leave);
      final held = app.fakeApi.hold();
      await tester.submit(_leave, settle: false);
      app.router.router.go('/account');
      await tester.pumpAndSettle();
      held.offline();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
