import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/map_link.dart';
import 'package:sahabul/core/phone_link.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/info_card.dart';
import 'package:sahabul/widgets/cards/row_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/text/detail_title.dart';
import 'package:sahabul/widgets/text/note_text.dart';
import 'package:sahabul/widgets/text/section_title.dart';

import '../../support/ad_screens.dart';
import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';

void main() {
  const pitchRow = 'Saha sayfası';
  const mapRow = 'Yol tarifi';
  const staff = [Visitor.owner, Visitor.employee, Visitor.admin];

  List<String> notes(WidgetTester tester) => [
    for (final note in tester.widgetList<NoteText>(find.byType(NoteText))) note.text,
  ];

  List<String> sections(WidgetTester tester) => [
    for (final title in tester.widgetList<SectionTitle>(find.byType(SectionTitle))) title.text,
  ];

  AppRow row(WidgetTester tester, String label) =>
      tester.widget<AppRow>(find.widgetWithText(AppRow, label));

  group('FR-41: oyuncunun rezervasyonu', () {
    testWidgets('gelecek: bilgiler, yol tarifi ve iptal', (tester) async {
      await openBooking(tester, playerBookingJson());
      expect(find.text('Rezervasyon'), findsOneWidget);
      expect(tester.status, ('Kesinleşti', StatusTone.positive));
      final title = tester.widget<DetailTitle>(find.byType(DetailTitle));
      expect((title.title, title.subtitle), ('Merkez Halı Saha', 'A Sahası · Kadıköy, İstanbul'));
      expect(tester.info, [
        [('Tarih', 'Pzt 28 Aralık'), ('Saat', '21:00–22:00'), ('Tutar', '1.500 TL')],
      ]);
      expect(tester.rows, [pitchRow, mapRow, openAdRow, cancelRow]);
      expect(row(tester, mapRow).kind, AppRowKind.external);
      expect(row(tester, cancelRow).kind, AppRowKind.danger);
      expect(notes(tester), ['Maça 3 saat kalana kadar iptal edersen ücretin tamamı iade edilir.']);
      expect(sections(tester), isEmpty);
    });

    for (final (name, started, note) in const [
      ('3 saatten az kaldıysa', false, 'Maça 3 saatten az kaldığı için iptal edilemez.'),
      ('maç sürüyorsa', true, 'Maç oynanıyor, artık iptal edilemez.'),
    ]) {
      testWidgets('$name iptal satırı yoktur, nedeni yazar', (tester) async {
        await openBooking(
          tester,
          playerBookingJson({'cancellable': false, 'started': started, 'adAllowed': !started}),
        );
        expect(tester.status.$1, 'Kesinleşti');
        expect(tester.rows, [pitchRow, mapRow, if (!started) openAdRow]);
        expect(notes(tester), [note]);
      });
    }

    testWidgets('oynandı: yalnız bilgiler ve saha sayfası', (tester) async {
      await openBooking(tester, pastBookingJson());
      expect(tester.status, ('Oynandı', StatusTone.neutral));
      expect(tester.info.single, hasLength(3));
      expect(tester.rows, [pitchRow]);
      expect(notes(tester), isEmpty);
    });

    testWidgets('gün ve saat Türkiye saatiyle yazar', (tester) async {
      await openBooking(tester, playerBookingJson({'startsAt': '2026-12-28T21:00:00Z'}));
      expect(tester.info.single.take(2), [('Tarih', 'Sal 29 Aralık'), ('Saat', '00:00–01:00')]);
    });

    testWidgets('parçaların arası 13, etiketle başlığın arası 6', (tester) async {
      await openBooking(tester, playerBookingJson());
      final tag = tester.getRect(find.byType(StatusTag));
      final title = tester.getRect(find.byType(DetailTitle));
      final info = tester.getRect(find.byType(InfoCard));
      final [links, ad, cancel] = [
        for (final element in find.byType(RowCard).evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ];
      final note = tester.getRect(find.byType(NoteText));
      expect(title.top - tag.bottom, 6);
      expect(info.top - title.bottom, 13);
      expect(links.top - info.bottom, 13);
      expect(ad.top - links.bottom, 13);
      expect(note.top - ad.bottom, 13);
      expect(cancel.top - note.bottom, 13);
    });
  });

  group('FR-44: oyuncunun iptal edilmiş rezervasyonu', () {
    for (final (role, canceller) in const [
      ('OWNER', 'İşletme'),
      ('EMPLOYEE', 'İşletme'),
      ('ADMIN', 'Yönetici'),
    ]) {
      testWidgets('$role iptal ettiyse gerekçe ve iade yazar', (tester) async {
        await openBooking(tester, cancelledBookingJson(role: role, reason: 'Zemin bakımı'));
        expect(tester.status, ('İptal edildi', StatusTone.negative));
        expect(tester.info, [
          [
            ('Tarih ve saat', 'Pzt 28 Aralık · 21:00–22:00'),
            ('İptal eden', '$canceller, 26 Aralık'),
            ('Gerekçe', 'Zemin bakımı'),
          ],
          [('İade tutarı', '1.500 TL'), ('İade tarihi', '26 Aralık')],
        ]);
        expect(sections(tester), ['İade']);
        expect(tester.rows, [pitchRow]);
        expect(notes(tester), isEmpty);
      });
    }

    testWidgets('kendisi iptal ettiyse gerekçe yoktur', (tester) async {
      await openBooking(tester, cancelledBookingJson(role: 'PLAYER'));
      expect(tester.info.first, [
        ('Tarih ve saat', 'Pzt 28 Aralık · 21:00–22:00'),
        ('İptal eden', 'Sen, 26 Aralık'),
      ]);
    });
  });

  group('oyuncunun bağlantıları', () {
    testWidgets('FR-23: yol tarifi sahanın adresini açar, açılamazsa şerit çıkar', (tester) async {
      final launch = MapLink.launch;
      addTearDown(() => MapLink.launch = launch);
      final opened = <Uri>[];
      var works = true;
      MapLink.launch = (url) async {
        opened.add(url);
        return works;
      };
      await openBooking(tester, playerBookingJson());
      await tester.tapRow(mapRow);
      expect(opened.single.queryParameters['query'], 'Örnek Mah. 1. Sok. No: 1, Kadıköy, İstanbul');
      expect(find.byType(SnackBar), findsNothing);

      works = false;
      await tester.tapRow(mapRow);
      expect(stripText('Harita açılamadı.'), findsOneWidget);
    });

    testWidgets('saha sayfasından dönünce ayrıntı iskeletsiz yenilenir', (tester) async {
      final app = await openBooking(tester, playerBookingJson());
      await tester.tapRow(pitchRow);
      expect(app.location, '/pitches/4');
      expect(app.fakeApi.requests, isEmpty);

      final held = app.fakeApi.hold();
      await app.back(tester);
      expect(app.location, '/bookings/40');
      expect(tester.status.$1, 'Kesinleşti');
      held.reply(200, playerBookingJson({'cancellable': false}));
      await tester.pumpAndSettle();
      expect('${app.fakeApi.requests.single}', 'GET $bookingPath');
      expect(tester.rows, isNot(contains(cancelRow)));
    });
  });

  group('FR-30, 69: işletme ve yönetici', () {
    for (final visitor in staff) {
      testWidgets('${visitor.name} müşteriyi, telefonunu ve kaynağı görür', (tester) async {
        await openBooking(tester, staffBookingJson(), visitor: visitor);
        expect(tester.status.$1, 'Kesinleşti');
        expect(sections(tester), ['Müşteri']);
        expect(tester.info, [
          [('Tarih', 'Pzt 28 Aralık'), ('Saat', '21:00–22:00'), ('Tutar', '1.500 TL')],
          [('Ad soyad', 'Örnek Müşteri'), ('Kaynak', 'Uygulama, kartla ödendi')],
        ]);
        expect(tester.rows, ['+90 555 000 00 09', cancelRow]);
        expect(notes(tester), isEmpty);
      });
    }

    testWidgets('telefon rezervasyonunda tesiste ödenir ve giren kişi yazar', (tester) async {
      await openBooking(tester, phoneBookingJson(), visitor: Visitor.owner);
      expect(tester.info.first.last, ('Tutar', '1.500 TL, tesiste ödenir'));
      expect(tester.info.last.last, ('Kaynak', 'Telefon, Örnek Çalışan girdi'));
    });

    testWidgets('FR-42: başlamış ve oynanmış maçta iptal satırı yoktur', (tester) async {
      final app = await openBooking(
        tester,
        staffBookingJson({'cancellable': false, 'started': true}),
        visitor: Visitor.owner,
      );
      expect(tester.rows, ['+90 555 000 00 09']);
      expect(notes(tester), isEmpty);

      await app.back(tester);
      app.fakeApi.reply(
        200,
        staffBookingJson({'cancellable': false, 'started': true, 'ended': true}),
      );
      await app.push(tester, AppRoutes.booking(40));
      expect(tester.status, ('Oynandı', StatusTone.neutral));
      expect(tester.rows, ['+90 555 000 00 09']);
    });

    testWidgets('iptal edilmişse iptal edenin adı, Türkiye tarihi ve gerekçe yazar', (
      tester,
    ) async {
      await openBooking(
        tester,
        staffBookingJson({
          'status': 'CANCELLED',
          'cancellable': false,
          'cancellation': cancellationJson(
            role: 'EMPLOYEE',
            name: 'Örnek Çalışan',
            reason: 'Zemin bakımı',
            at: '2025-12-31T22:00:00Z',
          ),
        }),
        visitor: Visitor.owner,
      );
      expect(tester.status, ('İptal edildi', StatusTone.negative));
      expect(tester.info.first, hasLength(3));
      expect(tester.info.last, [
        ('Ad soyad', 'Örnek Müşteri'),
        ('Kaynak', 'Uygulama, kartla ödendi'),
        ('İptal eden', 'Örnek Çalışan, 1 Ocak'),
        ('Gerekçe', 'Zemin bakımı'),
      ]);
      expect(sections(tester), ['Müşteri']);
      expect(tester.rows, ['+90 555 000 00 09']);
    });

    testWidgets('oyuncunun iptalinde gerekçe satırı yoktur', (tester) async {
      await openBooking(
        tester,
        staffBookingJson({
          'status': 'CANCELLED',
          'cancellable': false,
          'cancellation': cancellationJson(role: 'PLAYER', name: 'Örnek Müşteri'),
        }),
        visitor: Visitor.employee,
      );
      expect(tester.info.last.last, ('İptal eden', 'Örnek Müşteri, 26 Aralık'));
    });

    testWidgets('telefon satırı arama uygulamasını açar, açılamazsa şerit çıkar', (tester) async {
      final launch = PhoneLink.launch;
      addTearDown(() => PhoneLink.launch = launch);
      final opened = <Uri>[];
      var works = true;
      PhoneLink.launch = (url) async {
        opened.add(url);
        return works;
      };
      await openBooking(tester, staffBookingJson(), visitor: Visitor.owner);
      expect(row(tester, '+90 555 000 00 09').kind, AppRowKind.external);
      await tester.tapRow('+90 555 000 00 09');
      expect('${opened.single}', 'tel:+905550000009');
      expect(find.byType(SnackBar), findsNothing);

      works = false;
      await tester.tapRow('+90 555 000 00 09');
      expect(stripText('Arama uygulaması açılamadı.'), findsOneWidget);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken iskelet durur, başlık yerinde kalır', (tester) async {
      final app = await startBookings(tester);
      final held = app.fakeApi.hold();
      app.router.router.push(AppRoutes.booking(40));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Rezervasyon'), findsWidgets);
      expect(
        [
          for (final box in tester.widgetList<SkeletonBox>(find.byType(SkeletonBox)))
            (box.width, box.height, box.radius),
        ],
        [
          (84, 22, 6),
          (210, 26, 6),
          (160, 14, 5),
          (double.infinity, 140, 14),
          (double.infinity, 74, 14),
          (double.infinity, 74, 14),
        ],
      );
      held.reply(200, playerBookingJson());
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
    });

    testWidgets('bağlantı ve sunucu hatasından sonra "Yeniden dene" yükler', (tester) async {
      final app = await startBookings(tester);
      app.fakeApi.offline();
      await app.push(tester, AppRoutes.booking(40));
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      app.fakeApi.reply(500);
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      app.fakeApi.reply(200, playerBookingJson());
      await tester.submit('Yeniden dene');
      expect(tester.status.$1, 'Kesinleşti');
    });
  });
}
