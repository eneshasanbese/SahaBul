import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/bars/bottom_panel.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/fields/day_picker.dart';
import 'package:sahabul/widgets/pitch/slot_grid.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/text/centered_line.dart';

import '../../support/pitch_page_screen.dart';
import '../../support/screen.dart';

void main() {
  group('Günler', () {
    testWidgets('FR-26: bugün ve sonraki 14 gün; bugün tarihsiz, başka gün tarihle istenir', (
      tester,
    ) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi
        ..when('GET', pitchPath, 200, pitchPageJson())
        ..reply(200, daySlotsJson());
      await showPitchPage(tester, app, Visitor.player);
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath']);
      expect(tester.days.days, hasLength(15));
      expect(tester.days.days.first, DateTime.utc(2026, 12, 26));
      expect(tester.days.days.last, DateTime.utc(2027, 1, 9));
      expect(tester.days.selected, DateTime.utc(2026, 12, 26));

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, daySlotsJson(day: 28));
      await tester.tapDay(28);
      expect(app.fakeApi.log, ['GET $slotsPath 2026-12-28']);
      expect(tester.days.selected, DateTime.utc(2026, 12, 28));

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, daySlotsJson());
      await tester.tap(find.text('Bugün'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.log, ['GET $slotsPath']);
    });

    testWidgets('seçili güne yeniden dokunmak istek göndermez, seçim kalır', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      await tester.tap(find.text('Bugün'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.log, isEmpty);
      expect(tester.selectedHour, '21:00');
    });

    testWidgets('bugün, telefonun değil backend\'in günüdür', (tester) async {
      await openPitchPage(tester, day: daySlotsJson(day: 27, today: 27));
      expect(tester.days.today, DateTime.utc(2026, 12, 27));
      expect(tester.days.days.first, DateTime.utc(2026, 12, 27));
      expect(tester.days.selected, DateTime.utc(2026, 12, 27));
    });

    testWidgets('gece yarısı geçtiyse "Bugün" yeni gündür', (tester) async {
      final app = await openPitchPage(tester);
      Countdown.now = () => DateTime.utc(2026, 12, 26, 21, 5);
      app.fakeApi.reply(200, daySlotsJson(day: 27, today: 27));
      await app.reopen(tester);
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath']);
      expect(tester.days.selected, DateTime.utc(2026, 12, 27));
      expect(tester.days.days.last, DateTime.utc(2027, 1, 10));
    });

    testWidgets('geç gelen eski günün cevabı yazılmaz', (tester) async {
      final app = await openPitchPage(tester);
      final late = app.fakeApi.hold();
      await tester.tapDay(27, settle: false);
      app.fakeApi.reply(200, daySlotsJson(day: 28, slots: [slotJson(28, 9)]));
      await tester.tapDay(28);
      late.reply(200, daySlotsJson(day: 27, slots: [slotJson(27, 10)]));
      await tester.pumpAndSettle();
      expect(tester.hours, ['09:00']);
      expect(tester.days.selected, DateTime.utc(2026, 12, 28));
    });

    testWidgets('gün değişirken sayfanın kalanı yerinden oynamaz', (tester) async {
      final app = await openPitchPage(
        tester,
        day: daySlotsJson(slots: [for (var hour = 10; hour < 24; hour++) slotJson(26, hour)]),
      );
      double reviewsTop() => tester.getTopLeft(find.text('Yorumlar')).dy;
      final before = reviewsTop();

      final next = app.fakeApi.hold();
      await tester.tapDay(28, settle: false);
      expect(find.byType(SmallSpinner), findsOneWidget);
      expect(find.byType(SlotGrid), findsNothing);
      expect(reviewsTop(), before);

      next.offline();
      await tester.pumpAndSettle();
      expect(find.text('Bağlantı kurulamadı. Yeniden dene', findRichText: true), findsOneWidget);
      expect(reviewsTop(), before);
      expect(find.text('Sentetik çim.'), findsOneWidget);
      expect(tester.days.selected, DateTime.utc(2026, 12, 28));

      app.fakeApi.requests.clear();
      app.fakeApi.reply(500);
      tester.widget<CenteredLine>(find.byType(CenteredLine).first).link!.onTap();
      await tester.pumpAndSettle();
      expect(app.fakeApi.log, ['GET $slotsPath 2026-12-28']);
      expect(find.text('Bir sorun oluştu. Yeniden dene', findRichText: true), findsOneWidget);
      expect(reviewsTop(), before);
    });

    testWidgets('kapalı gün ve saati kalmamış bugün', (tester) async {
      final app = await openPitchPage(tester, day: daySlotsJson(slots: []));
      String box() => tester.widget<InfoBox>(find.byType(InfoBox)).text;
      expect(box(), 'Bugün için saat kalmadı. Başka bir gün seç.');
      expect(find.byType(SlotGrid), findsNothing);

      app.fakeApi.reply(200, daySlotsJson(day: 28, closed: true, slots: []));
      await tester.tapDay(28);
      expect(box(), 'Saha bu gün kapalı. Başka bir gün seç.');
    });
  });

  group('Saat seçimi', () {
    testWidgets('FR-25: seçilir, başka saate geçer, yeniden dokununca kalkar', (tester) async {
      await openPitchPage(tester);
      expect(tester.selectedHour, isNull);

      await tester.tapHour('21:00');
      expect(tester.selectedHour, '21:00');
      expect(tester.bar, ['Cmt 26 Aralık · 21:00–22:00', '1.800 TL', reserve]);
      expect(find.text('Seçili'), findsOneWidget);

      await tester.tapHour('22:00');
      expect(tester.selectedHour, '22:00');
      expect(tester.bar.first, 'Cmt 26 Aralık · 22:00–23:00');

      await tester.tapHour('22:00');
      expect(tester.selectedHour, isNull);
      expect(find.byType(BottomPanel), findsNothing);
      expect(find.text('Seçili'), findsNothing);
    });

    testWidgets('dolu saate dokunulmaz', (tester) async {
      await openPitchPage(tester);
      await tester.tapHour('20:00');
      expect(tester.selectedHour, isNull);
      expect(find.byType(BottomPanel), findsNothing);
      InkWell inkOf(String hour) => tester.widget<InkWell>(
        find.ancestor(of: tester.hourBox(hour), matching: find.byType(InkWell)).first,
      );
      expect(inkOf('20:00').onTap, isNull);
      expect(inkOf('21:00').onTap, isNotNull);
      final style = tester.widget<Text>(tester.hourBox('20:00')).style!;
      expect(style.decoration, TextDecoration.lineThrough);
      expect(tester.widget<Text>(tester.hourBox('21:00')).style!.decoration, isNull);
    });

    testWidgets('gün değişince seçim hemen kalkar', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      final next = app.fakeApi.hold();
      await tester.tapDay(28, settle: false);
      expect(find.byType(BottomPanel), findsNothing);
      next.reply(200, daySlotsJson(day: 28));
      await tester.pumpAndSettle();
      expect(tester.selectedHour, isNull);
    });

    testWidgets('FR-18: 23:00 gece yarısı biter; 00:00 seçilen günün ilk saatidir', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('23:00');
      expect(tester.bar.first, 'Cmt 26 Aralık · 23:00–00:00');

      app.fakeApi.reply(
        200,
        daySlotsJson(
          day: 27,
          slots: [slotJson(27, 0, price: 1250.5), slotJson(27, 9, price: 1200)],
        ),
      );
      await tester.tapDay(27);
      await tester.tapHour('00:00');
      expect(tester.bar.take(2), ['Paz 27 Aralık · 00:00–01:00', '1.250,50 TL']);
    });

    testWidgets('öne gelince yenilenir; seçim ve kaydırma yeri kalır', (tester) async {
      final app = await openPitchPage(tester, size: const Size(360, 640));
      await tester.tapHour('21:00');
      final before = tester.getTopLeft(tester.hourBox('21:00'));
      app.fakeApi.reply(
        200,
        daySlotsJson(slots: [slotJson(26, 20), slotJson(26, 21, price: 1750), slotJson(26, 22)]),
      );
      await app.reopen(tester);
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath']);
      expect(tester.hours, ['20:00', '21:00', '22:00']);
      expect(tester.bar.take(2), ['Cmt 26 Aralık · 21:00–22:00', '1.750 TL']);
      expect(tester.getTopLeft(tester.hourBox('21:00')), before);
    });

    testWidgets('dolan saatin seçimi kalkar, yeniden boşalınca seçilmez', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi.reply(200, daySlotsJson(slots: [slotJson(26, 21, available: false)]));
      await app.reopen(tester);
      expect(find.byType(BottomPanel), findsNothing);

      app.fakeApi.reply(200, daySlotsJson());
      await app.reopen(tester);
      expect(tester.selectedHour, isNull);
    });

    testWidgets('yenilenemezse saatler ve seçim kalır', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi.offline();
      await app.reopen(tester);
      expect(tester.hours, hasLength(4));
      expect(tester.selectedHour, '21:00');
    });

    testWidgets('sayfa açık dururken istek gitmez', (tester) async {
      final app = await openPitchPage(tester);
      await tester.pump(const Duration(minutes: 10));
      expect(app.fakeApi.log, isEmpty);
    });
  });

  group('Adresteki gün ve saat', () {
    const location = '/pitches/4?date=2027-01-05&hour=21';
    Map<String, dynamic> january({bool available = true}) => {
      ...daySlotsJson(),
      'date': '2027-01-05',
      'slots': [
        {...slotJson(26, 20), 'startsAt': '2027-01-05T17:00:00Z'},
        {...slotJson(26, 21, available: available), 'startsAt': '2027-01-05T18:00:00Z'},
      ],
    };

    testWidgets('gün ve saat seçili gelir, günün kutusu görünür', (tester) async {
      await openPitchPage(tester, location: location, day: january());
      expect(tester.days.selected, DateTime.utc(2027, 1, 5));
      expect(tester.bar.first, 'Sal 5 Ocak · 21:00–22:00');
      final day = find.descendant(of: find.byType(DayPicker), matching: find.text('5'));
      expect(tester.getCenter(day).dx, inInclusiveRange(0, 360));
    });

    testWidgets('saatler sahadan önce gelirse seçim çubuğu sahayı bekler', (tester) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      final pitch = app.fakeApi.hold();
      app.fakeApi.reply(200, january());
      await showPitchPage(tester, app, Visitor.guest, location: location);
      expect(find.byType(BottomPanel), findsNothing);
      pitch.reply(200, pitchPageJson());
      await tester.pumpAndSettle();
      expect(tester.bar.first, 'Sal 5 Ocak · 21:00–22:00');
    });

    testWidgets('geçmiş günün hatası geç gelirse sonradan seçilen gün kalır', (tester) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi.when('GET', pitchPath, 200, pitchPageJson());
      final late = app.fakeApi.hold();
      await showPitchPage(
        tester,
        app,
        Visitor.player,
        location: '/pitches/4?date=2026-12-20',
        settle: false,
      );
      app.fakeApi.reply(200, daySlotsJson(day: 28));
      await tester.tapDay(28);
      late.error('DATE_OUT_OF_RANGE');
      await tester.pumpAndSettle();
      expect(app.fakeApi.log.last, 'GET $slotsPath 2026-12-28');
      expect(tester.days.selected, DateTime.utc(2026, 12, 28));
      expect(tester.hours, hasLength(4));
    });

    testWidgets('gün backend\'e gönderilir; bağlantı hatasından sonra saat yine seçilir', (
      tester,
    ) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi
        ..when('GET', pitchPath, 200, pitchPageJson())
        ..offline();
      await showPitchPage(tester, app, Visitor.guest, location: location);
      expect(app.fakeApi.log.last, 'GET $slotsPath 2027-01-05');

      app.fakeApi.reply(200, january());
      tester.widget<CenteredLine>(find.byType(CenteredLine).first).link!.onTap();
      await tester.pumpAndSettle();
      expect(tester.selectedHour, '21:00');
    });

    testWidgets('saat doluysa yalnız gün seçilir; sonradan boşalınca seçilmez', (tester) async {
      final app = await openPitchPage(tester, location: location, day: january(available: false));
      expect(tester.days.selected, DateTime.utc(2027, 1, 5));
      expect(find.byType(BottomPanel), findsNothing);

      app.fakeApi.reply(200, january());
      await app.reopen(tester);
      expect(app.fakeApi.log.last, 'GET $slotsPath 2027-01-05');
      expect(tester.selectedHour, isNull);
    });

    testWidgets('gün değişince adresteki saat unutulur', (tester) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi
        ..when('GET', pitchPath, 200, pitchPageJson())
        ..offline();
      await showPitchPage(tester, app, Visitor.guest, location: location);
      app.fakeApi.reply(200, daySlotsJson(day: 28));
      await tester.drag(find.byType(DayPicker), const Offset(600, 0));
      await tester.tapDay(28);
      expect(tester.hours, hasLength(4));
      expect(tester.selectedHour, isNull);
    });

    testWidgets('geçmiş gün "Bugün"e döner, saat unutulur, istek bir kez yinelenir', (
      tester,
    ) async {
      setScreen(tester, const Size(360, 1800));
      final app = pitchPageApp();
      await app.pump(tester);
      app.fakeApi
        ..when('GET', pitchPath, 200, pitchPageJson())
        ..error('DATE_OUT_OF_RANGE')
        ..reply(200, daySlotsJson());
      await showPitchPage(
        tester,
        app,
        Visitor.player,
        location: '/pitches/4?date=2026-12-20&hour=21',
      );
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath 2026-12-20', 'GET $slotsPath']);
      expect(tester.days.selected, DateTime.utc(2026, 12, 26));
      expect(tester.hours, hasLength(4));
      expect(tester.selectedHour, isNull);
    });

    testWidgets('adresteki gün bugünse gece yarısından sonra kayar', (tester) async {
      final app = await openPitchPage(tester, location: '/pitches/4?date=2026-12-26&hour=21');
      expect(tester.selectedHour, '21:00');
      app.fakeApi.reply(200, daySlotsJson(day: 27, today: 27));
      await app.reopen(tester);
      expect(app.fakeApi.log.last, 'GET $slotsPath');
    });

    for (final query in ['date=dun&hour=21', 'date=2026-02-31&hour=21', 'hour=21']) {
      testWidgets('"$query" yok sayılır, "Bugün" açılır', (tester) async {
        setScreen(tester, const Size(360, 1800));
        final app = pitchPageApp();
        await app.pump(tester);
        app.fakeApi
          ..when('GET', pitchPath, 200, pitchPageJson())
          ..reply(200, daySlotsJson());
        await showPitchPage(tester, app, Visitor.player, location: '/pitches/4?$query');
        expect(app.fakeApi.log.last, 'GET $slotsPath');
        expect(tester.selectedHour, isNull);
      });
    }

    testWidgets('bozuk saat yok sayılır, gün seçilir', (tester) async {
      await openPitchPage(tester, location: '/pitches/4?date=2027-01-05&hour=x', day: january());
      expect(tester.days.selected, DateTime.utc(2027, 1, 5));
      expect(tester.selectedHour, isNull);
    });
  });
}
