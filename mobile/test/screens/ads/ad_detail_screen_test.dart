import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/option_ring.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/detail_title.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';

const _send = 'İstek gönder';
const _payNote =
    'Ücreti sahada ilan sahibine ödersin; uygulama tahsil etmez. '
    'İsteğin kabul edilirse birbirinizin telefonunu görürsünüz.';
const _lastHour = '**Maça 1 saatten az kaldı.** İsteğin kabul edilirse katılımdan vazgeçemezsin.';

/// İlanı görme ve istek gönderme.
void main() {
  /// İsteği gönderilmiş ilan.
  final sentAd = requestedAdJson('PENDING', request: {'createdAt': '2026-12-26T11:30:00Z'});

  void expectGone(WidgetTester tester) {
    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect(
      (view.icon, view.title, view.text),
      (LucideIcons.users, 'Bu ilan artık yok', 'İlan kaldırılmış veya kapanmış olabilir.'),
    );
    expect(tester.button('Yeniden dene'), findsNothing);
    expect(tester.selectedRow, isNull);
    expect(find.text('İlan'), findsOneWidget);
  }

  group('FR-49: ilan', () {
    testWidgets('bilgileri, notu, ücretsiz ve dolu satırlarıyla çizilir', (tester) async {
      await openAd(tester, adDetailJson({'note': 'Yelek getirin.'}));
      expect(find.text('İlan'), findsOneWidget);
      expect(find.byType(StatusTag), findsNothing);
      final title = tester.widget<DetailTitle>(find.byType(DetailTitle));
      expect((title.title, title.subtitle), ('Merkez Halı Saha', 'A Sahası · Kadıköy, İstanbul'));
      expect(tester.info.single, [
        ('Tarih ve saat', 'Sal 29 Aralık · 20:00–21:00'),
        ('İlanı açan', 'Örnek Sahip'),
        ('Not', 'Yelek getirin.'),
      ]);
      expect(tester.sections, ['Aranan oyuncular']);
      expect(tester.spots, ['1 yer', '2 yer', 'Doldu']);
      expect(find.text('İyi · kişi başı 150 TL'), findsOneWidget);
      expect(find.text('Orta · Ücretsiz'), findsOneWidget);
      expect(tester.infoBoxes, [_payNote]);
      expect(tester.widget<InfoBox>(find.byType(InfoBox)).textAlign, TextAlign.center);
      expect(tester.selectedRow, isNull);
    });

    testWidgets('notu yoksa satırı yoktur; maç bugünse "Bugün" yazar', (tester) async {
      await openAd(tester, adDetailJson({'startsAt': '2026-12-26T17:00:00Z'}));
      expect(tester.info.single, [
        ('Tarih ve saat', 'Bugün, Cmt 26 Aralık · 20:00–21:00'),
        ('İlanı açan', 'Örnek Sahip'),
      ]);
    });

    testWidgets('gün Türkiye saatine göre bulunur', (tester) async {
      await openAd(tester, adDetailJson({'startsAt': '2026-12-26T21:00:00Z'}));
      expect(tester.info.single.first.$2, 'Paz 27 Aralık · 00:00–01:00');
    });
  });

  group('FR-51: istek gönderme', () {
    testWidgets('dolmamış satır seçilir, seçim değişir ve kalkar', (tester) async {
      final app = await openAd(tester, adDetailJson());
      expect(find.byType(OptionRing), findsNWidgets(3));
      List<bool> rings() => [
        for (final ring in tester.widgetList<OptionRing>(find.byType(OptionRing))) ring.selected,
      ];
      expect(rings(), [false, false, false]);

      await tester.tapPosition('Defans');
      expect(tester.selectedRow, isNull);

      await tester.tapPosition('Forvet');
      expect(tester.selectedRow, 'Forvet · İyi');
      expect(find.text('kişi başı 150 TL'), findsOneWidget);
      expect(rings(), [true, false, false]);

      await tester.tapPosition('Kaleci');
      expect(tester.selectedRow, 'Kaleci · Orta');
      expect(find.text('Ücretsiz'), findsOneWidget);
      expect(rings(), [false, true, false]);

      await tester.tapPosition('Kaleci');
      expect(tester.selectedRow, isNull);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('satırın kimliği gider; isteğin görünür, ilan yeniden istenmez', (tester) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Kaleci');
      final held = app.fakeApi.hold();
      await tester.submit(_send, settle: false);
      expect(tester.isBusy(_send), isTrue);

      await tester.tapPosition('Forvet');
      expect(tester.selectedRow, 'Kaleci · Orta');
      await tester.submit(_send, settle: false);
      expect(app.fakeApi.sent, ['POST $sendPath']);
      expect(app.fakeApi.requests.single.body, {'positionId': 22});

      held.reply(201, sentAd);
      await tester.pumpAndSettle();
      expect(tester.sections, ['Aranan oyuncular', 'İsteğin']);
      expect(tester.status, ('Cevap bekliyor', StatusTone.neutral));
      expect(tester.hasRings, isFalse);
      expect(tester.selectedRow, isNull);
      expect(tester.infoBoxes, isEmpty);
      expect(app.fakeApi.sent, hasLength(1));
      await tester.tapPosition('Forvet');
      expect(tester.selectedRow, isNull);
    });

    testWidgets('FR-54: son 1 saatte uyarı satır seçilmeden görünür', (tester) async {
      await openAd(tester, adDetailJson({'lastHour': true}));
      expect(tester.infoBoxes, [_lastHour, _payNote]);
      final warning = tester.widget<InfoBox>(find.byType(InfoBox).first);
      expect((warning.icon, warning.textAlign), (LucideIcons.triangleAlert, null));
      await tester.tapPosition('Forvet');
      expect(tester.button(_send), findsOneWidget);
    });

    testWidgets('bağlantı hatasında seçim kalır; istek önceden gittiyse "Yeniden dene" gösterir', (
      tester,
    ) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Forvet');
      app.fakeApi.offline();
      await tester.submit(_send);
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(tester.selectedRow, 'Forvet · İyi');

      app.fakeApi.error('ALREADY_REQUESTED', status: 409);
      app.fakeApi.reply(200, sentAd);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sent, ['POST $sendPath', 'POST $sendPath', 'GET $adPath']);
      expect(tester.status.$1, 'Cevap bekliyor');
      expect(find.byType(SnackBar), findsNothing);
    });

    group('satır az önce dolduysa', () {
      testWidgets('yenileme başarısız olsa da satır dolu görünür', (tester) async {
        final app = await openAd(tester, adDetailJson());
        await tester.tapPosition('Forvet');
        app.fakeApi.error('POSITION_FULL', status: 409);
        final refresh = app.fakeApi.hold();
        await tester.submit(_send);
        expect(tester.spots, ['Doldu', '2 yer', 'Doldu']);
        expect(find.text('Bu yer az önce doldu. Başka bir satır seç.'), findsOneWidget);
        expect(tester.button(_send), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(app.fakeApi.sent, ['POST $sendPath', 'GET $adPath']);

        refresh.offline();
        await tester.pumpAndSettle();
        expect(tester.spots, ['Doldu', '2 yer', 'Doldu']);
        await tester.tapPosition('Forvet');
        expect(tester.selectedRow, isNull);

        await tester.tapPosition('Kaleci');
        expect(tester.selectedRow, 'Kaleci · Orta');
        await tester.tapPosition('Kaleci');
        expect(find.textContaining('Bu yer az önce doldu.'), findsNothing);
      });

      testWidgets('boş satır kalmadıysa bunu yazar, yenilenince boşalan yer görünür', (
        tester,
      ) async {
        final app = await openAd(tester, adDetailJson({'positions': adRows(1, 0)}));
        await tester.tapPosition('Forvet');
        app.fakeApi.error('POSITION_FULL', status: 409);
        final refresh = app.fakeApi.hold();
        await tester.submit(_send);
        expect(find.text('Bu yer az önce doldu. Başka boş yer yok.'), findsOneWidget);

        refresh.reply(200, adDetailJson({'positions': adRows(0, 1)}));
        await tester.pumpAndSettle();
        expect(tester.spots, ['Doldu', '1 yer', 'Doldu']);
        expect(find.text('Bu yer az önce doldu. Başka bir satır seç.'), findsOneWidget);
      });
    });

    testWidgets('yenilenen ilanda dolan satırın seçimi kalkar, boş satırınki kalır', (
      tester,
    ) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Forvet');
      app.fakeApi.reply(200, adDetailJson());
      await leaveAndReturn(tester, app);
      expect(tester.selectedRow, 'Forvet · İyi');

      app.fakeApi.reply(200, adDetailJson({'positions': adRows(0)}));
      await leaveAndReturn(tester, app);
      expect(tester.selectedRow, isNull);
      expect(find.textContaining('Bu yer az önce doldu.'), findsNothing);
    });
  });

  group('FR-55: ilan artık yoksa', () {
    testWidgets('açarken yazar', (tester) async {
      final app = await startAd(tester);
      app.fakeApi.error('NOT_FOUND', status: 404);
      await app.push(tester, AppRoutes.ad(9));
      expectGone(tester);
    });

    testWidgets('istek gönderirken yazar', (tester) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Forvet');
      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.submit(_send);
      expectGone(tester);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('ekrana dönünce yazar; başka hatada eski ilan kalır', (tester) async {
      final app = await openAd(tester, adDetailJson());
      app.fakeApi.offline();
      await leaveAndReturn(tester, app);
      expect(find.byType(DetailTitle), findsOneWidget);
      app.fakeApi.error('NOT_FOUND', status: 404);
      await leaveAndReturn(tester, app);
      expectGone(tester);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken iskelet durur, başlık yerinde kalır', (tester) async {
      final app = await startAd(tester);
      final held = app.fakeApi.hold();
      app.router.router.push(AppRoutes.ad(9));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('İlan'), findsWidgets);
      expect(
        [
          for (final box in tester.widgetList<SkeletonBox>(find.byType(SkeletonBox)))
            (box.width, box.height, box.radius),
        ],
        [
          (210, 26, 6),
          (160, 14, 5),
          (double.infinity, 150, 14),
          (140, 22, 6),
          (double.infinity, 174, 14),
        ],
      );
      held.reply(200, adDetailJson());
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
    });

    testWidgets('bağlantı ve sunucu hatasından sonra "Yeniden dene" yükler', (tester) async {
      final app = await startAd(tester);
      app.fakeApi.offline();
      await app.push(tester, AppRoutes.ad(9));
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      app.fakeApi.reply(500);
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      app.fakeApi.reply(200, adDetailJson());
      await tester.submit('Yeniden dene');
      expect(find.byType(DetailTitle), findsOneWidget);
    });

    testWidgets('istek sürerken geri dönülürse hata oluşmaz, şerit çıkmaz', (tester) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Forvet');
      final held = app.fakeApi.hold();
      await tester.submit(_send, settle: false);
      await app.back(tester);
      held.offline();
      await tester.pumpAndSettle();
      expect(app.location, isNot(AppRoutes.ad(9)));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('satır dolduğu için yenilenirken geri dönülürse hata oluşmaz', (tester) async {
      final app = await openAd(tester, adDetailJson());
      await tester.tapPosition('Forvet');
      app.fakeApi.error('POSITION_FULL', status: 409);
      final refresh = app.fakeApi.hold();
      await tester.submit(_send);
      await app.back(tester);
      refresh.reply(200, adDetailJson());
      await tester.pumpAndSettle();
    });
  });
}
