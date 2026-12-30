import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/phone_link.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/icon_tap.dart';
import 'package:sahabul/widgets/cards/person_row.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/text/app_link.dart';
import 'package:sahabul/widgets/text/detail_title.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';

const _accept = 'Kabul et';
const _reject = 'Reddet';
const _close = 'İlanı kapat';
const _phoneNote = 'Kabul ettiğin oyuncularla birbirinizin telefonunu görürsünüz.';
const _changed = 'Bu istek artık cevap beklemiyor.';

/// İlan sahibinin gördüğü ilan (docs/05 Ekran 14).
void main() {
  /// Forvete iki istek, dolu defansa bir istek; kaleci kabul edilmiş.
  Map<String, dynamic> busyAd([Map<String, dynamic> changes = const {}]) => ownAdJson({
    'positions': adRows(1, 1),
    'requests': [adRequestJson(7), adRequestJson(8, positionId: 23), adRequestJson(9)],
    'participants': [adParticipantJson(5, positionId: 22)],
    'totalRequestCount': 4,
    ...changes,
  });

  Finder removeIcon(String name) =>
      find.byWidgetPredicate((widget) => widget is IconTap && widget.label == '$name çıkar');

  Future<void> openRemoveSheet(WidgetTester tester) async {
    await tester.tap(removeIcon('Oyuncu 5'));
    await tester.pumpAndSettle();
    expect(find.byType(SheetFrame), findsOneWidget);
  }

  group('FR-52, 53: görünüm', () {
    testWidgets('istekler geliş sırasıyla, katılanlar telefonlarıyla görünür', (tester) async {
      await openAd(tester, busyAd({'note': 'Yelek getirin.'}));
      expect(tester.status, ('Açık', StatusTone.positive));
      expect(tester.info.single, [
        ('Tarih ve saat', 'Sal 29 Aralık · 20:00–21:00'),
        ('Not', 'Yelek getirin.'),
      ]);
      expect(tester.sections, ['Aranan oyuncular', 'İstekler (3)', 'Katılanlar (1)']);
      expect(tester.spots, ['1/2', '1/2', '1/1']);
      expect(tester.hasRings, isFalse);
      expect(tester.people, [
        ('Oyuncu 7', 'Forvet · İyi için istek'),
        ('Oyuncu 8', 'Defans · Başlangıç için istek'),
        ('Oyuncu 9', 'Forvet · İyi için istek'),
        ('Oyuncu 5', 'Kaleci · Orta'),
      ]);
      expect(find.text('+90 555 000 00 05'), findsOneWidget);
      expect(tester.infoBoxes, isEmpty);
      expect(tester.rows, [_close]);
      expect(tester.notes, ['Bu satır dolu. Bir oyuncu ayrılırsa kabul edebilirsin.', _phoneNote]);
      expect(tester.canAnswer('Oyuncu 7', _accept), isTrue);
      expect(tester.canAnswer('Oyuncu 8', _accept), isFalse);
      expect(tester.canAnswer('Oyuncu 8', _reject), isTrue);
    });

    testWidgets('etiketle başlığın arası 6', (tester) async {
      await openAd(tester, busyAd());
      final tag = tester.getRect(find.byType(StatusTag));
      expect(tester.getRect(find.byType(DetailTitle)).top - tag.bottom, 6);
    });

    testWidgets('hiç istek gelmediyse ve hepsi cevaplandıysa ayrı yazar', (tester) async {
      final app = await openAd(tester, ownAdJson());
      expect(tester.sections, ['Aranan oyuncular', 'İstekler']);
      expect(tester.notes.first, 'Henüz istek yok. Yeni istek gelince bildirim alırsın.');

      app.fakeApi.reply(200, ownAdJson({'totalRequestCount': 1}));
      await leaveAndReturn(tester, app);
      expect(tester.notes.first, 'Cevap bekleyen istek yok.');
    });

    testWidgets('katılanın numarası bağlantıdır, arama uygulamasını açar', (tester) async {
      final launch = PhoneLink.launch;
      addTearDown(() => PhoneLink.launch = launch);
      final opened = <Uri>[];
      var works = true;
      PhoneLink.launch = (url) async {
        opened.add(url);
        return works;
      };
      await openAd(tester, busyAd());
      final phone = find.widgetWithText(AppLink, '+90 555 000 00 05');
      expect(tester.getSize(phone).height, greaterThanOrEqualTo(32));
      await tester.tap(phone);
      await tester.pumpAndSettle();
      expect('${opened.single}', 'tel:+905550000005');
      expect(find.byType(SnackBar), findsNothing);

      works = false;
      await tester.tap(phone);
      await tester.pumpAndSettle();
      expect(stripText('Arama uygulaması açılamadı.'), findsOneWidget);
    });
  });

  group('FR-52: kabul ve ret', () {
    testWidgets('kabul edilen katılanlara geçer; sürerken başka cevap gitmez', (tester) async {
      final app = await openAd(tester, busyAd());
      final held = app.fakeApi.hold();
      await tester.answer('Oyuncu 7', _accept, settle: false);
      for (final person in ['Oyuncu 7', 'Oyuncu 8', 'Oyuncu 9']) {
        expect(tester.canAnswer(person, _reject), isFalse, reason: person);
        expect(tester.canAnswer(person, _accept), isFalse, reason: person);
      }
      await tester.answer('Oyuncu 9', _reject, settle: false);
      expect(app.fakeApi.sent, ['POST /api/join-requests/7/accept']);

      held.reply(
        200,
        ownAdJson({
          'status': 'FULL',
          'positions': adRows(0, 0),
          'participants': [adParticipantJson(5, positionId: 22), adParticipantJson(7)],
          'totalRequestCount': 4,
        }),
      );
      await tester.pumpAndSettle();
      expect(tester.status, ('Doldu', StatusTone.neutral));
      expect(tester.infoBoxes, ['Bütün yerler doldu. Biri ayrılırsa ilan yeniden açılır.']);
      expect(tester.sections, ['Aranan oyuncular', 'İstekler', 'Katılanlar (2)']);
      expect(tester.spots, ['2/2', '2/2', '1/1']);
      expect(app.fakeApi.sent, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('reddedilen listeden kalkar, düğmeler yeniden açılır', (tester) async {
      final app = await openAd(tester, busyAd());
      app.fakeApi.reply(
        200,
        busyAd({
          'requests': [adRequestJson(9)],
        }),
      );
      await tester.answer('Oyuncu 7', _reject);
      expect(app.fakeApi.sent, ['POST /api/join-requests/7/reject']);
      expect(tester.sections[1], 'İstekler (1)');
      expect(tester.canAnswer('Oyuncu 9', _accept), isTrue);
    });

    for (final label in [_accept, _reject]) {
      testWidgets('istek artık beklemiyorsa ekran yenilenir ve şerit çıkar ($label)', (
        tester,
      ) async {
        final app = await openAd(tester, busyAd());
        app.fakeApi.error('JOIN_REQUEST_CHANGED', status: 409);
        app.fakeApi.reply(200, busyAd({'requests': <Object>[]}));
        await tester.answer('Oyuncu 7', label);
        expect(app.fakeApi.sent.last, 'GET $adPath');
        expect(tester.sections[1], 'İstekler');
        expect(stripText(_changed), findsOneWidget);
      });
    }

    testWidgets('satır bu sırada dolduysa ekran şeritsiz yenilenir', (tester) async {
      final app = await openAd(tester, busyAd());
      app.fakeApi.error('POSITION_FULL', status: 409);
      app.fakeApi.reply(200, busyAd({'positions': adRows(0, 1)}));
      await tester.answer('Oyuncu 7', _accept);
      expect(app.fakeApi.sent.last, 'GET $adPath');
      expect(tester.spots.first, '2/2');
      expect(tester.canAnswer('Oyuncu 7', _accept), isFalse);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('bağlantı hatasında kart kalır, "Yeniden dene" aynı cevabı gönderir', (
      tester,
    ) async {
      final app = await openAd(tester, busyAd());
      app.fakeApi.offline();
      await tester.answer('Oyuncu 9', _reject);
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(tester.sections[1], 'İstekler (3)');

      app.fakeApi.reply(200, busyAd({'requests': <Object>[]}));
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, List.filled(2, 'POST /api/join-requests/9/reject'));
      expect(tester.sections[1], 'İstekler');
    });

    testWidgets('sürerken geri dönülürse hata oluşmaz, şerit çıkmaz', (tester) async {
      final app = await openAd(tester, busyAd());
      for (final offline in [true, false]) {
        final held = app.fakeApi.hold();
        await tester.answer('Oyuncu 7', _accept, settle: false);
        await app.back(tester);
        app.fakeApi.reply(200, busyAd());
        if (offline) {
          held.offline();
        } else {
          held.error('JOIN_REQUEST_CHANGED', status: 409);
        }
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        if (offline) await app.push(tester, AppRoutes.ad(9));
      }
    });
  });

  group('FR-72: oyuncu çıkarma', () {
    testWidgets('pencere adı ve satırı yazar; onaylanınca çıkarır', (tester) async {
      final app = await openAd(tester, busyAd());
      await openRemoveSheet(tester);
      expect(find.text('Oyuncu 5 çıkarılsın mı?'), findsOneWidget);
      expect(
        find.text(
          'Kaleci · Orta satırındaki yer boşalır. Oyuncuya bildirim gider ve bu ilana yeniden '
          'istek gönderemez.',
        ),
        findsOneWidget,
      );
      app.fakeApi.reply(200, busyAd({'participants': <Object>[]}));
      await tester.submit('Çıkar');
      expect(app.fakeApi.sent, ['POST /api/join-requests/5/remove']);
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.sections, ['Aranan oyuncular', 'İstekler (3)']);
    });

    for (final (code, text) in const [
      ('LAST_HOUR', 'Maça 1 saatten az kaldığı için oyuncu çıkarılamaz.'),
      ('AD_CLOSED', 'İlan kapandığı için oyuncu çıkarılamaz.'),
    ]) {
      testWidgets('$code yazısı pencerede kalır, kapatınca ilan yenilenir', (tester) async {
        final app = await openAd(tester, busyAd());
        await openRemoveSheet(tester);
        app.fakeApi.error(code);
        await tester.submit('Çıkar');
        expect(find.text(text), findsOneWidget);
        app.fakeApi.reply(200, busyAd({'lastHour': true}));
        await tester.tapText('Vazgeç');
        expect(app.fakeApi.sent.last, 'GET $adPath');
        expect(removeIcon('Oyuncu 5'), findsNothing);
      });
    }

    testWidgets('oyuncu kendisi ayrıldıysa pencere yazısız kapanır', (tester) async {
      final app = await openAd(tester, busyAd());
      await openRemoveSheet(tester);
      app.fakeApi.error('JOIN_REQUEST_CHANGED', status: 409);
      app.fakeApi.reply(200, busyAd({'participants': <Object>[]}));
      await tester.submit('Çıkar');
      expect(find.byType(SheetFrame), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.sections, ['Aranan oyuncular', 'İstekler (3)']);
    });

    testWidgets('son 1 saatte simge yoktur, ilan kapatılabilir', (tester) async {
      await openAd(tester, busyAd({'lastHour': true}));
      expect(removeIcon('Oyuncu 5'), findsNothing);
      expect(find.widgetWithText(PersonRow, '+90 555 000 00 05'), findsOneWidget);
      expect(tester.rows, [_close]);
    });
  });

  group('FR-55: ilanı kapatma', () {
    testWidgets('kapanınca katılanlar ve telefonları kalır', (tester) async {
      final app = await openAd(tester, busyAd());
      await tester.tapRow(_close);
      expect(find.text('İlan kapatılsın mı?'), findsOneWidget);
      expect(
        find.text(
          'Bekleyen istekler düşer ve ilan yeniden açılmaz. Kabul ettiğin oyuncular maça '
          'katılmaya devam eder, telefonlar görünür kalır.',
        ),
        findsOneWidget,
      );
      app.fakeApi.reply(
        200,
        busyAd({'status': 'CLOSED', 'closeReason': 'OWNER', 'requests': <Object>[]}),
      );
      await tester.submit(_close);
      expect(app.fakeApi.sent, ['POST $adPath/close']);
      expect(tester.status, ('Kapandı', StatusTone.neutral));
      expect(tester.infoBoxes, ['İlanı kapattın.']);
      expect(tester.sections, ['Katılanlar (1)']);
      expect(find.text('+90 555 000 00 05'), findsOneWidget);
      expect(removeIcon('Oyuncu 5'), findsNothing);
      expect(tester.rows, isEmpty);
      expect(tester.notes, isEmpty);
    });

    for (final (name, ad, short) in [
      ('istek ve katılan yoksa', ownAdJson({'totalRequestCount': 1}), true),
      (
        'yalnız istek varsa',
        ownAdJson({
          'requests': [adRequestJson(7)],
        }),
        false,
      ),
      (
        'yalnız katılan varsa',
        ownAdJson({
          'participants': [adParticipantJson(5)],
        }),
        false,
      ),
    ]) {
      testWidgets('$name açıklama ${short ? 'kısadır' : 'uzundur'}', (tester) async {
        await openAd(tester, ad);
        await tester.tapRow(_close);
        expect(find.text('İlan yeniden açılmaz.'), short ? findsOneWidget : findsNothing);
      });
    }

    for (final (reason, text) in const [
      (null, 'Maça 30 dakikadan az kaldığı için ilan kapandı.'),
      ('OWNER', 'İlanı kapattın.'),
      ('BOOKING_CANCELLED', 'Rezervasyon iptal edildiği için ilan kapandı.'),
      ('REMOVED', 'İlan yönetici tarafından kaldırıldı.'),
      ('SUSPENDED', 'Hesabın askıya alındığı için ilan kapandı.'),
    ]) {
      testWidgets('kapanma nedeni $reason ise yazısı', (tester) async {
        await openAd(tester, ownAdJson({'status': 'CLOSED', 'closeReason': reason}));
        expect(tester.infoBoxes, [text]);
        expect(tester.sections, isEmpty);
      });
    }
  });
}
