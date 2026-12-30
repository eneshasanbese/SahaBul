import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/screens/calendar/slot_list.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/calendar/day_summary.dart';
import 'package:sahabul/widgets/calendar/slot_gap_note.dart';
import 'package:sahabul/widgets/calendar/slot_row.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/record_row.dart';
import 'package:sahabul/widgets/fields/day_picker.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';
import 'package:sahabul/widgets/text/inner_header.dart';
import 'package:sahabul/widgets/text/main_header.dart';

import '../../support/calendar_json.dart';
import '../../support/calendar_screen.dart';
import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/pitch_screen.dart' show PitchTester;
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _suspendedText =
    '**İşletme sahibinin hesabı askıda.** Yalnız takvimi görebilir ve rezervasyon iptal '
    'edebilirsin.';
const _taken = 'Bu saat az önce doldu. Başka bir saat seç.';
const _notBookable = 'Bu saat artık seçilemez. Başka bir saat seç.';
const _notPublished = 'Yayında olmayan sahaya telefon rezervasyonu girilemez.';
const _pricesMissing = 'Fiyatlar girilmeden telefon rezervasyonu girilemez.';
const _connectionText = 'Bağlantı kurulamadı. Yeniden dene.';
const _nameLabel = 'Müşterinin adı soyadı';
const _phoneLabel = 'Müşterinin telefonu';
const _save = 'Rezervasyonu kaydet';

void main() {
  late TestApp app;

  Future<void> open(
    WidgetTester tester, {
    Visitor visitor = Visitor.owner,
    Map<String, dynamic>? business,
    Map<String, dynamic>? day,
    Size size = const Size(360, 1400),
  }) async {
    app = await openCalendar(tester, visitor: visitor, business: business, day: day, size: size);
  }

  List<String> requests() => [for (final request in app.fakeApi.requests) '$request'];

  /// Yalnız günün saatlerini isteyen adresler ve seçilen gün.
  List<(String, Object?)> dayRequests() => [
    for (final request in app.fakeApi.requests)
      if (request.path.startsWith('/api/pitches/')) (request.path, request.query['date']),
  ];

  /// Gün özetindeki tarih ve sayılar.
  List<String> summary(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: find.byType(DaySummary), matching: find.byType(Text)),
    ))
      text.data!,
  ];

  List<String> boxes(WidgetTester tester) => [
    for (final box in tester.widgetList<InfoBox>(find.byType(InfoBox))) box.text,
  ];

  double listOffset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: find.byType(SlotList), matching: find.byType(Scrollable)),
      )
      .position
      .pixels;

  /// Ayın aynı günü iki kez varsa sondaki, yani ileridekidir.
  Finder dayBox(int day) =>
      find.descendant(of: find.byType(DayPicker), matching: find.text('$day')).last;

  Future<void> tapDay(WidgetTester tester, int day) async {
    final box = dayBox(day);
    await tester.ensureVisible(box);
    await tester.pumpAndSettle();
    await tester.tap(box);
    await tester.pumpAndSettle();
  }

  DayPicker picker(WidgetTester tester) => tester.widget<DayPicker>(find.byType(DayPicker));

  void expectSkeleton(WidgetTester tester) => expect(find.byType(SkeletonBox), findsNWidgets(17));

  group('açılış', () {
    testWidgets('önce sahalar, sonra ilk sahanın bugünü istenir', (tester) async {
      setScreen(tester, const Size(360, 1400));
      app = await startCalendar(tester, Visitor.owner);
      final business = app.fakeApi.hold();
      final day = app.fakeApi.hold();
      await app.session.open(TestApp.sessionToken, sessionUserOf(Visitor.owner));
      await tester.pumpBusy();
      expect(requests(), ['GET $businessPath']);
      expect(find.byType(AppTabs), findsNothing);
      expect(find.byType(DayPicker), findsOneWidget);
      expectSkeleton(tester);

      business.reply(200, calendarJson());
      await tester.pumpBusy();
      expect(requests(), ['GET $businessPath', 'GET $dayPath']);
      expect(app.fakeApi.requests.last.query, isEmpty);
      expect(tester.widget<AppTabs>(find.byType(AppTabs)).labels, ['A Sahası', 'B Sahası']);
      expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 0);
      expect(find.byType(DayPicker), findsOneWidget);
      expectSkeleton(tester);

      day.reply(200, calendarDayJson());
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(find.widgetWithText(MainHeader, 'Takvim'), findsOneWidget);
      expect(summary(tester), ['Cmt 26 Aralık', '2 rezervasyon · 3 boş saat']);
    });

    testWidgets('sahalar gelmeden seçilen gün, sahalar gelince istenir', (tester) async {
      setScreen(tester, const Size(360, 1400));
      app = await startCalendar(tester, Visitor.owner);
      final business = app.fakeApi.hold();
      app.fakeApi.reply(200, calendarDayJson(date: '2026-12-27'));
      await app.session.open(TestApp.sessionToken, sessionUserOf(Visitor.owner));
      await tester.pumpBusy();
      await tester.tap(dayBox(27));
      await tester.pumpBusy();
      expect(requests(), ['GET $businessPath']);
      expect(picker(tester).selected, DateTime.utc(2026, 12, 27));

      business.reply(200, calendarJson());
      await tester.pumpAndSettle();
      expect(dayRequests(), [(dayPath, '2026-12-27')]);
      expect(summary(tester).first, 'Paz 27 Aralık');
    });

    testWidgets('FR-25: beş tür saat kendi yazılarıyla çizilir', (tester) async {
      await open(tester);
      expect(tester.slotTexts(10), ['10:00', 'Örnek Oyuncu', '900 TL', 'Uygulama']);
      expect(tester.slotTexts(18), ['18:00', 'Örnek Müşteri', '1.250,50 TL', 'Telefon']);
      expect(tester.slotTexts(19), ['19:00', 'Ödeme bekliyor', "En geç 18:07'de boşalır"]);
      expect(tester.slotTexts(22), ['22:00', 'Kapalı', 'Örnek Çalışan kapattı']);
      expect(tester.slotTexts(20), ['20:00', 'Boş', '1.500 TL']);
      expect(tester.slotTexts(17), ['17:00', 'Boş']);
      expect(find.byType(SlotRow), findsNWidgets(16));
    });

    testWidgets('FR-30: fiyatı eksik sahada boş saat "Fiyat eksik" yazar', (tester) async {
      await open(tester, day: calendarDayJson(slots: slotsJson(price: null)));
      expect(tester.slotTexts(20), ['20:00', 'Boş', 'Fiyat eksik']);
    });

    testWidgets('FR-18: gece saatleri başta, not yerindedir', (tester) async {
      await open(tester);
      final note = tester.getTopLeft(find.byType(SlotGapNote)).dy;
      expect(find.text('02:00–10:00 arası kapalı'), findsOneWidget);
      expect(tester.getTopLeft(slotRow(1)).dy, lessThan(note));
      expect(tester.getTopLeft(slotRow(10)).dy, greaterThan(note));
    });

    testWidgets('artı simgesi yalnız başlamamış boş saattedir', (tester) async {
      await open(tester);
      Finder plus(int hour) =>
          find.descendant(of: slotRow(hour), matching: find.byIcon(LucideIcons.plus));
      expect(plus(20), findsOneWidget);
      expect(plus(17), findsNothing);
      expect(find.byIcon(LucideIcons.plus), findsNWidgets(3));
    });

    testWidgets('ödeme bekleyen, başlamış boş ve başlamış kapalı saate dokunulmaz', (tester) async {
      await open(tester);
      for (final hour in [19, 17, 11]) {
        await tester.tapSlot(hour);
        expect(find.byType(SheetFrame), findsNothing, reason: '$hour');
        expect(app.location, AppRoutes.calendar, reason: '$hour');
      }
    });

    testWidgets('FR-43: rezervasyona dokununca ayrıntısı açılır, başlamış olsa da', (tester) async {
      await open(tester);
      for (final (hour, id) in [(10, 80), (18, 84)]) {
        await tester.tapSlot(hour);
        expect(app.location, AppRoutes.booking(id));
        app.fakeApi.reply(200, calendarDayJson());
        await app.back(tester);
      }
    });
  });

  group('gün ve saha', () {
    testWidgets('FR-26, FR-30: 30 gün öncesinden 14 gün sonrasına, bugün seçili', (tester) async {
      await open(tester);
      final days = picker(tester).days;
      expect((days.first, days.last), (DateTime.utc(2026, 11, 26), DateTime.utc(2027, 1, 9)));
      expect(days, hasLength(45));
      expect(picker(tester).selected, DateTime.utc(2026, 12, 26));
    });

    testWidgets('FR-26: başka gün tarihle, bugün tarihsiz istenir', (tester) async {
      await open(tester);
      app.fakeApi
        ..reply(200, calendarDayJson(date: '2026-12-27', slots: []))
        ..reply(200, calendarDayJson());
      await tapDay(tester, 27);
      expect(summary(tester), ['Paz 27 Aralık']);
      expect(picker(tester).selected, DateTime.utc(2026, 12, 27));
      await tapDay(tester, 26);
      expect(dayRequests(), [(dayPath, '2026-12-27'), (dayPath, null)]);

      await tapDay(tester, 26);
      await tester.tapText('A Sahası');
      expect(dayRequests(), hasLength(2), reason: 'seçiliye dokunmak istek göndermez');
    });

    testWidgets('saha değişince gün, gün değişince saha korunur', (tester) async {
      await open(tester);
      app.fakeApi
        ..reply(200, calendarDayJson(date: '2026-12-27', slots: []))
        ..reply(200, calendarDayJson(date: '2026-12-27', slots: []))
        ..reply(200, calendarDayJson(date: '2026-12-28', slots: []));
      await tapDay(tester, 27);
      await tester.tapText('B Sahası');
      expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 1);
      await tapDay(tester, 28);
      expect(dayRequests(), [
        (dayPath, '2026-12-27'),
        ('/api/pitches/5/calendar', '2026-12-27'),
        ('/api/pitches/5/calendar', '2026-12-28'),
      ]);
    });

    testWidgets('geç gelen eski günün cevabı yazılmaz', (tester) async {
      await open(tester);
      final late = app.fakeApi.hold();
      app.fakeApi.reply(200, calendarDayJson(date: '2026-12-28', slots: []));
      await tester.tap(dayBox(27));
      await tester.pumpBusy();
      await tapDay(tester, 28);
      late.reply(200, calendarDayJson(date: '2026-12-27'));
      await tester.pumpAndSettle();
      expect(summary(tester), ['Pzt 28 Aralık']);
      expect(picker(tester).selected, DateTime.utc(2026, 12, 28));
    });

    testWidgets('gösterilmeyen gün "Bugün"e döner, istek bir kez yinelenir', (tester) async {
      await open(tester);
      app.fakeApi
        ..error('DATE_OUT_OF_RANGE')
        ..reply(200, calendarDayJson(date: '2026-12-25', today: '2026-12-25'));
      await tapDay(tester, 27);
      expect(dayRequests(), [(dayPath, '2026-12-27'), (dayPath, null)]);
      expect(picker(tester).selected, DateTime.utc(2026, 12, 25));
      expect(picker(tester).today, DateTime.utc(2026, 12, 25));

      app.fakeApi.error('DATE_OUT_OF_RANGE');
      await tester.tapText('B Sahası');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      expect(dayRequests(), hasLength(3));
    });

    testWidgets('bugün açılınca içinde bulunulan saat üsttedir', (tester) async {
      await open(tester, size: const Size(360, 640));
      double top(int hour) =>
          tester.getTopLeft(slotRow(hour)).dy - tester.getTopLeft(find.byType(SlotList)).dy;
      expect(top(17), closeTo(0, 0.5));

      app.fakeApi.reply(
        200,
        calendarDayJson(
          date: '2026-12-27',
          slots: [
            for (var hour = 8; hour < 24; hour++)
              slotJson(hour, 'FREE', day: 27, fields: {'price': 900}),
          ],
        ),
      );
      await tapDay(tester, 27);
      expect(top(8), closeTo(0, 0.5));
    });

    testWidgets('kaydırınca gün özeti ve üstü yerinde kalır', (tester) async {
      await open(tester, size: const Size(360, 640));
      final before = tester.getTopLeft(find.byType(DaySummary));
      await tester.drag(find.byType(SlotList), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(DaySummary)), before);
      expect(slotRow(12).hitTestable(), findsOneWidget);
    });
  });

  group('yenileme', () {
    testWidgets('ekrana dönünce ve uygulama öne gelince arkada yenilenir, kaydırma kalır', (
      tester,
    ) async {
      await open(tester, size: const Size(360, 640));
      await tester.drag(find.byType(SlotList), const Offset(0, 200));
      await tester.pumpAndSettle();
      final offset = listOffset(tester);

      await app.push(tester, AppRoutes.booking(80));
      app.fakeApi.requests.clear();
      final day = app.fakeApi.hold();
      await tester.binding.handlePopRoute();
      await tester.pumpBusy();
      expect(requests(), ['GET $businessPath', 'GET $dayPath']);
      expect(find.byType(SkeletonBox), findsNothing);
      day.reply(200, calendarDayJson(slots: slotsJson(changes: {20: phoneBookingFields('Yeni')})));
      await tester.pumpAndSettle();
      expect(summary(tester).last, '3 rezervasyon · 2 boş saat');
      expect(listOffset(tester), offset);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, calendarDayJson());
      await app.reopen(tester);
      expect(requests(), ['GET $businessPath', 'GET $dayPath']);
      expect(summary(tester).last, '2 rezervasyon · 3 boş saat');
      expect(listOffset(tester), offset);
    });

    testWidgets('yenilenemezse eski saatler kalır', (tester) async {
      await open(tester);
      app.fakeApi.offline();
      await app.reopen(tester);
      expect(requests(), hasLength(2));
      expect(summary(tester).last, '2 rezervasyon · 3 boş saat');
    });

    testWidgets('gece yarısı geçtiyse "Bugün" yeni gündür', (tester) async {
      await open(tester);
      app.fakeApi.reply(200, calendarDayJson(date: '2026-12-27', today: '2026-12-27', slots: []));
      await app.reopen(tester);
      expect(dayRequests(), [(dayPath, null)]);
      expect(summary(tester), ['Paz 27 Aralık']);
      expect(picker(tester).selected, DateTime.utc(2026, 12, 27));
      expect(picker(tester).today, DateTime.utc(2026, 12, 27));
      expect(picker(tester).days.last, DateTime.utc(2027, 1, 10));
      expect(tester.getCenter(find.text('Bugün')).dx, closeTo(180, 1), reason: 'bugün ortada');
    });

    testWidgets('bugün, telefonun değil backend\'in günüdür', (tester) async {
      Countdown.now = () => DateTime.utc(2026, 12, 26, 14, 30);
      await open(
        tester,
        day: calendarDayJson(date: '2026-12-25', today: '2026-12-25'),
      );
      expect(picker(tester).today, DateTime.utc(2026, 12, 25));
      expect(picker(tester).selected, DateTime.utc(2026, 12, 25));
    });

    testWidgets('ekran açık dururken kendiliğinden yenilenmez', (tester) async {
      await open(tester);
      await tester.pump(const Duration(minutes: 10));
      expect(requests(), isEmpty);
    });

    testWidgets('sahası olmayan işletmeye saha eklenince takvimi açılır', (tester) async {
      setScreen(tester, const Size(360, 1400));
      app = await startCalendar(tester, Visitor.owner);
      app.fakeApi.when('GET', businessPath, 200, calendarJson(pitches: []));
      await showCalendar(tester, app, Visitor.owner);
      expect(find.text('Henüz sahan yok'), findsOneWidget);

      app.fakeApi
        ..when('GET', businessPath, 200, calendarJson(pitches: ['A Sahası']))
        ..reply(200, calendarDayJson());
      await app.reopen(tester);
      expect(find.byType(SlotRow), findsNWidgets(16));
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('kapalı günde bilgi kutusu, özette yalnız tarih vardır', (tester) async {
      await open(tester, day: calendarDayJson(slots: []));
      expect(boxes(tester), [
        "Saha bu gün kapalı. Çalışma saatlerini Sahalar'dan değiştirebilirsin.",
      ]);
      expect(summary(tester), ['Cmt 26 Aralık']);
    });

    testWidgets('çalışma saati girilmemiş saha', (tester) async {
      await open(tester, day: calendarDayJson(slots: [], hoursEntered: false));
      expect(boxes(tester), [
        "Bu sahanın çalışma saatleri girilmemiş. Sahalar'dan ekleyebilirsin.",
      ]);
    });

    testWidgets('yöneticide ve askıda kutuda yalnız ilk cümle yazar', (tester) async {
      await open(
        tester,
        visitor: Visitor.admin,
        day: calendarDayJson(slots: []),
      );
      expect(boxes(tester), ['Saha bu gün kapalı.']);
      app.fakeApi.reply(200, calendarDayJson(slots: [], hoursEntered: false));
      await app.reopen(tester);
      expect(boxes(tester), ['Bu sahanın çalışma saatleri girilmemiş.']);
    });

    for (final (visitor, title, text) in [
      (
        Visitor.owner,
        'Henüz sahan yok',
        "Sahalar'dan ilk sahanı ekleyince saatleri burada görünür.",
      ),
      (
        Visitor.employee,
        'Henüz saha yok',
        'İşletme sahibi saha ekleyince saatleri burada görünür.',
      ),
      (Visitor.admin, 'Henüz saha yok', 'İşletme sahibi henüz saha eklemedi.'),
    ]) {
      testWidgets('sahasız işletme: ${visitor.name}', (tester) async {
        setScreen(tester, const Size(360, 640));
        app = await startCalendar(tester, visitor);
        app.fakeApi.reply(200, calendarJson(pitches: []));
        await showCalendar(tester, app, visitor);
        expect(find.text(title), findsOneWidget);
        expect(find.text(text), findsOneWidget);
        expect(tester.widget<StatusView>(find.byType(StatusView)).icon, LucideIcons.landPlot);
        expect(find.byType(AppTabs), findsNothing);
        expect(find.byType(DayPicker), findsNothing);
        if (visitor == Visitor.admin) {
          expect(find.widgetWithText(InnerHeader, 'Örnek Halı Saha'), findsOneWidget);
        }
      });
    }

    testWidgets('sahalar gelmezse yalnız başlık ve hata kalır', (tester) async {
      setScreen(tester, const Size(360, 1400));
      app = await startCalendar(tester, Visitor.owner);
      app.fakeApi.offline();
      await showCalendar(tester, app, Visitor.owner);
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      expect(find.byType(MainHeader), findsOneWidget);
      expect(find.byType(AppTabs), findsNothing);
      expect(find.byType(DayPicker), findsNothing);

      app.fakeApi
        ..reply(200, calendarJson())
        ..reply(200, calendarDayJson());
      await tester.submit('Yeniden dene');
      expect(find.byType(SlotRow), findsNWidgets(16));
    });

    testWidgets('günün saatleri gelmezse sekmeler ve gün seçici kalır', (tester) async {
      await open(tester);
      app.fakeApi.error('ACCESS_DENIED', status: 403);
      await tapDay(tester, 27);
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      expect(find.byType(AppTabs), findsOneWidget);
      expect(find.byType(DayPicker), findsOneWidget);
      expect(find.byType(DaySummary), findsNothing);

      app.fakeApi.reply(200, calendarDayJson(date: '2026-12-27', slots: []));
      await tester.submit('Yeniden dene');
      expect(dayRequests().last, (dayPath, '2026-12-27'));
      expect(summary(tester), ['Paz 27 Aralık']);
    });
  });

  group('FR-30: telefon rezervasyonu', () {
    Future<void> openForm(WidgetTester tester) async {
      await tester.tapSlot(20);
      await tester.tapText('Telefon rezervasyonu gir');
    }

    Future<void> fill(WidgetTester tester, {String name = ' Yeni Müşteri '}) async {
      await tester.enter(_nameLabel, name);
      await tester.enter(_phoneLabel, '05550000009');
      await tester.pumpAndSettle();
    }

    Map<String, dynamic> booked(String name) =>
        calendarDayJson(slots: slotsJson(changes: {20: phoneBookingFields(name)}));

    testWidgets('saat penceresi ve form saati, sahayı ve tutarı yazar', (tester) async {
      await open(tester);
      await tester.tapSlot(20);
      expect(find.text('Cmt 26 Aralık, 20:00–21:00'), findsOneWidget);
      expect(find.text('A Sahası · Boş · 1.500 TL'), findsOneWidget);
      expect(find.byType(AppRow), findsNWidgets(2));

      await tester.tapText('Telefon rezervasyonu gir');
      expect(find.text('Cmt 26 Aralık, 20:00–21:00'), findsNothing);
      expect(find.text('A Sahası, Cmt 26 Aralık, 20:00–21:00'), findsOneWidget);
      expect(boxes(tester), [
        'Tutar **1.500 TL**, tesiste ödenir. Rezervasyon bu fiyatla kaydedilir.',
      ]);
    });

    testWidgets('boş ve hatalı form istek göndermez', (tester) async {
      await open(tester);
      await openForm(tester);
      await tester.submit(_save);
      const phoneError = 'Cep telefonu 5 ile başlar ve 10 hanedir.';
      expect(tester.errorOf(_nameLabel), 'Müşterinin adını yaz.');
      expect(tester.errorOf(_phoneLabel), phoneError);

      await tester.enter(_nameLabel, 'a' * 101);
      await tester.enter(_phoneLabel, '4550000009');
      await tester.pump();
      expect(tester.errorOf(_nameLabel), isNull);
      expect(tester.errorOf(_phoneLabel), isNull);
      await tester.submit(_save);
      expect(tester.errorOf(_nameLabel), 'Müşterinin adı en çok 100 karakter olabilir.');
      expect(tester.errorOf(_phoneLabel), phoneError);
      expect(requests(), isEmpty);
    });

    testWidgets('FR-27: kaydedilir; istek ve yenileme sürerken pencere kapanmaz', (tester) async {
      await open(tester);
      await openForm(tester);
      await fill(tester);
      final saving = app.fakeApi.hold();
      final day = app.fakeApi.hold();
      await tester.submit(_save, settle: false);

      Future<void> expectStaysOpen() async {
        await tester.binding.handlePopRoute();
        await tester.pumpBusy();
        await tester.tapAt(const Offset(180, 20));
        await tester.pumpBusy();
        expect(tester.isBusy(_save), isTrue);
      }

      await expectStaysOpen();
      expect(requests(), ['POST $phoneBookingsPath']);
      expect(app.fakeApi.requests.single.body, {
        'startsAt': '2026-12-26T17:00:00Z',
        'customerName': 'Yeni Müşteri',
        'customerPhone': '+905550000009',
      });
      saving.reply(201, {'id': 91});
      await tester.pumpBusy();
      await expectStaysOpen();
      expect(requests(), ['POST $phoneBookingsPath', 'GET $dayPath']);

      day.reply(200, booked('Yeni Müşteri'));
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.slotTexts(20), ['20:00', 'Yeni Müşteri', '1.500 TL', 'Telefon']);
      expect(summary(tester).last, '3 rezervasyon · 2 boş saat');
      expect(requests(), hasLength(2));
    });

    testWidgets('yenileme sürerken uygulama öne gelirse saatler ikinci kez istenmez', (
      tester,
    ) async {
      await open(tester);
      await openForm(tester);
      await fill(tester);
      app.fakeApi.reply(201, {'id': 91});
      final day = app.fakeApi.hold();
      await tester.submit(_save, settle: false);
      await tester.pumpBusy();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpBusy();
      expect(dayRequests(), hasLength(1));

      day.reply(200, booked('Yeni Müşteri'));
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.slotTexts(20)[1], 'Yeni Müşteri');
    });

    for (final (code, text) in [
      ('SLOT_TAKEN', _taken),
      ('SLOT_NOT_BOOKABLE', _notBookable),
      ('PITCH_NOT_PUBLISHED', _notPublished),
      ('PRICES_MISSING', _pricesMissing),
    ]) {
      testWidgets('$code yazısı pencerededir; kapanınca saatler yenilenir', (tester) async {
        await open(tester);
        await openForm(tester);
        await fill(tester);
        app.fakeApi.error(code, status: 409);
        await tester.submit(_save);
        expect(find.text(text), findsOneWidget);
        expect(tester.textOf(_nameLabel), ' Yeni Müşteri ');
        expect(dayRequests(), isEmpty);

        app.fakeApi.reply(200, booked('Başka Müşteri'));
        await app.back(tester);
        expect(find.byType(SheetFrame), findsNothing);
        expect(tester.slotTexts(20)[1], 'Başka Müşteri');
      });
    }

    testWidgets('backend\'in alan hatası alanın altındadır', (tester) async {
      await open(tester);
      await openForm(tester);
      await fill(tester);
      app.fakeApi.error(
        'VALIDATION_FAILED',
        status: 400,
        fields: {'customerPhone': 'Backend telefonu beğenmedi.'},
      );
      await tester.submit(_save);
      expect(tester.errorOf(_phoneLabel), 'Backend telefonu beğenmedi.');
      expect(find.textContaining('Yeniden dene'), findsNothing);
    });

    testWidgets('hiç denenmeden kapanınca saatler istenmez', (tester) async {
      await open(tester);
      await openForm(tester);
      await app.back(tester);
      expect(requests(), isEmpty);
    });

    for (final serverError in [false, true]) {
      testWidgets('cevabı kaybolan rezervasyon kaydolmuşsa yeniden deneme başarılıdır; '
          'sunucu hatası: $serverError', (tester) async {
        await open(tester);
        await openForm(tester);
        await fill(tester);
        serverError ? app.fakeApi.reply(500) : app.fakeApi.offline();
        await tester.submit(_save);
        expect(find.byType(SheetFrame), findsOneWidget);

        app.fakeApi
          ..error('SLOT_TAKEN', status: 409)
          ..reply(200, booked('Yeni Müşteri'));
        await tester.submit(_save);
        expect(find.byType(SheetFrame), findsNothing);
        expect(tester.slotTexts(20)[1], 'Yeni Müşteri');
        expect(dayRequests(), hasLength(1));
      });
    }

    testWidgets('cevabı kaybolan denemeden sonra saat başkasınınsa dolduğu yazar', (tester) async {
      await open(tester);
      await openForm(tester);
      await fill(tester);
      app.fakeApi.reply(500);
      await tester.submit(_save);
      expect(find.text('Bir sorun oluştu. Yeniden dene.'), findsOneWidget);

      app.fakeApi
        ..error('SLOT_TAKEN', status: 409)
        ..reply(200, booked('Başka Müşteri'));
      await tester.submit(_save);
      expect(find.text(_taken), findsOneWidget);
    });

    testWidgets('cevap gelmişse aynı adlı rezervasyon başarı sayılmaz', (tester) async {
      await open(tester);
      await openForm(tester);
      await fill(tester);
      app.fakeApi.error('SLOT_TAKEN', status: 409);
      await tester.submit(_save);
      app.fakeApi.error('SLOT_TAKEN', status: 409);
      await tester.submit(_save);
      expect(find.text(_taken), findsOneWidget);
      expect(dayRequests(), isEmpty);
    });

    for (final (published, price, note, text) in [
      (false, 1500, '1.500 TL', _notPublished),
      (false, null, 'Fiyat eksik', _notPublished),
      (true, null, 'Fiyat eksik', _pricesMissing),
    ]) {
      testWidgets('yayında: $published, fiyat: $price; satırın yerinde bilgi kutusu', (
        tester,
      ) async {
        await open(
          tester,
          day: calendarDayJson(
            published: published,
            slots: slotsJson(price: price),
          ),
        );
        await tester.tapSlot(20);
        expect(find.text('A Sahası · Boş · $note'), findsOneWidget);
        expect(boxes(tester), [text]);
        expect(find.text('Telefon rezervasyonu gir'), findsNothing);
        await tester.tapText('Saati kapat');
        expect(tester.button('Kapat'), findsOneWidget);
      });
    }
  });

  group('FR-20, FR-21: kapatma ve açma', () {
    Future<void> openClose(WidgetTester tester, {int hour = 20}) async {
      await tester.tapSlot(hour);
      await tester.tapText('Saati kapat');
    }

    String? value(WidgetTester tester, String label) =>
        tester.widget<SelectField>(find.widgetWithText(SelectField, label)).value;

    List<String> options(WidgetTester tester) => [
      for (final row in tester.widgetList<OptionRow>(find.byType(OptionRow))) row.text,
    ];

    String? helper(WidgetTester tester) => tester.widget<FieldPair>(find.byType(FieldPair)).helper;

    Future<void> select(WidgetTester tester, String label, String hour) async {
      await tester.tapText(label, of: SelectField);
      await tester.tapText(hour, of: OptionRow);
    }

    testWidgets('başlangıç ve bitiş seçenekleri; başlangıç değişince bitiş döner', (tester) async {
      await open(tester);
      await openClose(tester);
      expect(find.text('A Sahası, Cmt 26 Aralık'), findsOneWidget);
      expect((value(tester, 'Başlangıç'), value(tester, 'Bitiş')), ('20:00', '21:00'));
      expect(helper(tester), '1 saat kapanacak.');

      await tester.tapText('Bitiş', of: SelectField);
      expect(find.text('Bitiş seç'), findsOneWidget);
      expect(options(tester), ['21:00', '22:00', '23:00', '00:00']);
      await tester.tapText('23:00', of: OptionRow);
      expect(helper(tester), '3 saat kapanacak.');

      await select(tester, 'Başlangıç', '20:00');
      expect(value(tester, 'Bitiş'), '23:00', reason: 'başlangıç değişmedi');

      await tester.tapText('Başlangıç', of: SelectField);
      expect(find.text('Başlangıç seç'), findsOneWidget);
      expect(options(tester), ['18:00', '19:00', '20:00', '21:00', '22:00', '23:00']);
      await tester.tapText('21:00', of: OptionRow);
      expect((value(tester, 'Başlangıç'), value(tester, 'Bitiş')), ('21:00', '22:00'));
      expect(helper(tester), '1 saat kapanacak.');
    });

    testWidgets('seçilen saatler kapatılır', (tester) async {
      await open(tester);
      await openClose(tester);
      await select(tester, 'Başlangıç', '21:00');
      await select(tester, 'Bitiş', '00:00');
      const closed = {'type': 'CLOSED', 'closureId': 8, 'closedByName': 'Örnek Sahip'};
      app.fakeApi
        ..reply(204)
        ..reply(200, calendarDayJson(slots: slotsJson(changes: {21: closed, 23: closed})));
      await tester.submit('Kapat');
      expect(requests(), ['POST $closuresPath', 'GET $dayPath']);
      expect(app.fakeApi.requests.first.body, {'startsAt': '2026-12-26T18:00:00Z', 'hourCount': 3});
      expect(find.byType(SheetFrame), findsNothing);
      expect(tester.slotTexts(21), ['21:00', 'Kapalı', 'Örnek Sahip kapattı']);
    });

    testWidgets('çakışmada rezervasyonlar listelenir; ayrıntıdan dönünce yenilenir', (
      tester,
    ) async {
      await open(tester);
      await openClose(tester);
      app.fakeApi
        ..reply(409, {'code': 'PITCH_HAS_BOOKINGS', 'conflicts': conflictsJson})
        ..reply(200, calendarDayJson());
      await tester.submit('Kapat');
      expect(find.text('Saatler kapatılamadı'), findsOneWidget);
      expect(find.text('Önce bu rezervasyonları iptal etmelisin:'), findsOneWidget);
      expect(tester.button('Kapat'), findsNothing);
      expect(find.byType(RecordRow), findsNWidgets(2));
      expect(dayRequests(), hasLength(1));

      await tester.tap(find.byType(RecordRow).last);
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.booking(84));
      app.fakeApi.reply(200, calendarDayJson());
      await app.back(tester);
      expect(dayRequests(), hasLength(2));
    });

    testWidgets('tek çakışmada açıklama tekildir', (tester) async {
      await open(tester);
      await openClose(tester);
      app.fakeApi
        ..reply(409, {
          'code': 'PITCH_HAS_BOOKINGS',
          'conflicts': [conflictsJson.last],
        })
        ..reply(200, calendarDayJson());
      await tester.submit('Kapat');
      expect(find.text('Önce bu rezervasyonu iptal etmelisin:'), findsOneWidget);
    });

    testWidgets('başlamış saat kapatılamaz: pencere kapanır, şerit çıkar', (tester) async {
      await open(tester);
      await openClose(tester);
      app.fakeApi
        ..error('SLOT_NOT_BOOKABLE', status: 409)
        ..reply(200, calendarDayJson());
      await tester.submit('Kapat');
      expect(find.byType(SheetFrame), findsNothing);
      expect(stripText(_notBookable), findsOneWidget);
      expect(dayRequests(), hasLength(1));
    });

    testWidgets('bağlantı yoksa pencere açık kalır, yeniden denenir', (tester) async {
      await open(tester);
      await openClose(tester);
      await select(tester, 'Bitiş', '22:00');
      app.fakeApi.offline();
      await tester.submit('Kapat');
      expect(find.text(_connectionText), findsOneWidget);
      expect(helper(tester), '2 saat kapanacak.');
      app.fakeApi
        ..reply(204)
        ..reply(200, calendarDayJson());
      await tester.submit('Kapat');
      expect(find.byType(SheetFrame), findsNothing);
    });

    testWidgets('kapalı saat onayla açılır', (tester) async {
      await open(tester);
      await tester.tapSlot(22);
      expect(find.text('Saat açılsın mı?'), findsOneWidget);
      expect(
        find.text('A Sahası, Cmt 26 Aralık, 22:00–23:00. Oyuncular bu saati yeniden ayırabilir.'),
        findsOneWidget,
      );
      expect(tester.widget<PrimaryButton>(tester.button('Saati aç')).danger, isFalse);
      await tester.tapText('Vazgeç');
      expect(requests(), isEmpty);

      await tester.tapSlot(22);
      app.fakeApi
        ..reply(204)
        ..reply(
          200,
          calendarDayJson(
            slots: slotsJson(
              changes: {
                22: {'type': 'FREE', 'price': 1500},
              },
            ),
          ),
        );
      await tester.submit('Saati aç');
      expect(requests(), ['DELETE $closuresPath/7', 'GET $dayPath']);
      expect(tester.slotTexts(22), ['22:00', 'Boş', '1.500 TL']);
    });

    testWidgets('başkasının açtığı saat açılmış sayılır', (tester) async {
      await open(tester);
      await tester.tapSlot(22);
      app.fakeApi
        ..error('NOT_FOUND', status: 404)
        ..reply(200, calendarDayJson());
      await tester.submit('Saati aç');
      expect(find.byType(SheetFrame), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(dayRequests(), hasLength(1));
    });

    testWidgets('başlamış saat açılamaz: pencere kapanır, şerit çıkar', (tester) async {
      await open(tester);
      await tester.tapSlot(22);
      app.fakeApi
        ..error('SLOT_NOT_BOOKABLE', status: 409)
        ..reply(200, calendarDayJson());
      await tester.submit('Saati aç');
      expect(find.byType(SheetFrame), findsNothing);
      expect(stripText(_notBookable), findsOneWidget);
      expect(dayRequests(), hasLength(1));
    });

    testWidgets('açılıp yenilenemezse eski satır kalmaz', (tester) async {
      await open(tester);
      await tester.tapSlot(22);
      app.fakeApi
        ..reply(204)
        ..offline();
      await tester.submit('Saati aç');
      expect(find.byType(SheetFrame), findsNothing);
      expect(find.byType(SlotRow), findsNothing);
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      expect(find.byType(DayPicker), findsOneWidget);

      app.fakeApi.reply(200, calendarDayJson());
      await tester.submit('Yeniden dene');
      app.fakeApi.offline();
      await app.reopen(tester);
      expect(find.byType(SlotRow), findsNWidgets(16), reason: 'saatler yeniden günceldir');
    });

    /// Uygulama öne gelince başlayan yenileme, saat açılırken hâlâ sürer.
    Future<HeldReply> reopenDuringRefresh(WidgetTester tester) async {
      final stale = app.fakeApi.hold();
      await app.reopen(tester);
      await tester.tapSlot(22);
      app.fakeApi.reply(204);
      return stale;
    }

    testWidgets('işlemden önce istenen cevap geç gelse de yazılmaz', (tester) async {
      await open(tester);
      final stale = await reopenDuringRefresh(tester);
      app.fakeApi.reply(
        200,
        calendarDayJson(
          slots: slotsJson(
            changes: {
              22: {'type': 'FREE', 'price': 1500},
            },
          ),
        ),
      );
      await tester.submit('Saati aç');
      expect(tester.slotTexts(22)[1], 'Boş');
      stale.reply(200, calendarDayJson());
      await tester.pumpAndSettle();
      expect(tester.slotTexts(22)[1], 'Boş');
    });

    testWidgets('işlemden önce istenen cevap, saatleri güncel saydırmaz', (tester) async {
      await open(tester);
      final stale = await reopenDuringRefresh(tester);
      final day = app.fakeApi.hold();
      await tester.submit('Saati aç', settle: false);
      await tester.pumpBusy();
      stale.reply(200, calendarDayJson());
      await tester.pumpBusy();
      day.offline();
      await tester.pumpAndSettle();
      expect(find.byType(SlotRow), findsNothing);
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
    });
  });

  group('yetki', () {
    testWidgets('FR-69: yönetici işletme adını ve takvimi görür, değiştiremez', (tester) async {
      await open(tester, visitor: Visitor.admin);
      expect(find.widgetWithText(InnerHeader, 'Örnek Halı Saha'), findsOneWidget);
      expect(find.byIcon(LucideIcons.plus), findsNothing);
      for (final hour in [20, 22]) {
        await tester.tapSlot(hour);
        expect(find.byType(SheetFrame), findsNothing);
      }
      await tester.tapSlot(18);
      expect(app.location, AppRoutes.booking(84));
      app.fakeApi.reply(200, calendarDayJson());
      await app.back(tester);
      expect(app.location, AppRoutes.businessCalendar(5));
      expect(requests(), ['GET $adminPath', 'GET $dayPath']);
      await app.back(tester);
      expect(app.location, AppRoutes.businesses);
    });

    testWidgets('yöneticide başlık ad gelene kadar "Takvim"dir; askı kutusu yoktur', (
      tester,
    ) async {
      setScreen(tester, const Size(360, 1400));
      app = await startCalendar(tester, Visitor.admin);
      await app.logIn(tester, Visitor.admin);
      final business = app.fakeApi.hold();
      app.router.router.push(AppRoutes.businessCalendar(5));
      await tester.pumpBusy();
      expect(find.widgetWithText(InnerHeader, 'Takvim'), findsOneWidget);
      app.fakeApi.reply(200, calendarDayJson());
      business.reply(200, calendarJson(ownerSuspended: true));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(InnerHeader, 'Örnek Halı Saha'), findsOneWidget);
      expect(boxes(tester), isEmpty);
    });

    testWidgets('FR-70: sahibi askıdaki çalışan yalnız görür ve rezervasyona gider', (
      tester,
    ) async {
      await open(tester, visitor: Visitor.employee, business: calendarJson(ownerSuspended: true));
      expect(boxes(tester), [_suspendedText]);
      expect(find.byIcon(LucideIcons.triangleAlert), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(InfoBox)).dy,
        lessThan(tester.getTopLeft(find.byType(DayPicker)).dy),
      );
      expect(find.byIcon(LucideIcons.plus), findsNothing);
      await tester.tapSlot(20);
      await tester.tapSlot(22);
      expect(find.byType(SheetFrame), findsNothing);
      await tester.tapSlot(18);
      expect(app.location, AppRoutes.booking(84));
    });

    for (final (hour, steps, button) in [
      (20, 'Saati kapat', 'Kapat'),
      (20, 'Telefon rezervasyonu gir', _save),
      (22, null, 'Saati aç'),
    ]) {
      testWidgets('FR-70: "$button" sırasında sahip askıya alınırsa', (tester) async {
        await open(tester, visitor: Visitor.employee);
        await tester.tapSlot(hour);
        if (steps != null) await tester.tapText(steps);
        if (button == _save) {
          await tester.enter(_nameLabel, 'Yeni Müşteri');
          await tester.enter(_phoneLabel, '5550000009');
        }
        app.fakeApi
          ..when('GET', businessPath, 200, calendarJson(ownerSuspended: true))
          ..error('OWNER_SUSPENDED', status: 403)
          ..reply(200, calendarDayJson());
        await tester.submit(button);
        expect(find.byType(SheetFrame), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(boxes(tester), [_suspendedText]);
        expect(find.byIcon(LucideIcons.plus), findsNothing);
        expect(requests().skip(1), unorderedEquals(['GET $businessPath', 'GET $dayPath']));

        await tester.tapSlot(18);
        expect(app.location, AppRoutes.booking(84));
      });
    }
  });
}
