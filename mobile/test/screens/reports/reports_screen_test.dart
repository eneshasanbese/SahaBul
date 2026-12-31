import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/report/income_card.dart';
import 'package:sahabul/widgets/report/occupancy_card.dart';
import 'package:sahabul/widgets/report/occupancy_table.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/text/main_header.dart';

import '../../support/form_tester.dart';
import '../../support/report_screen.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

const _colors = AppColors.light;
const _thisMonth = {'from': '2026-12-01', 'to': '2026-12-27'};
const _onePitch = {
  'pitches': [pitchA],
};
const _noPitches = {'pitches': <Object>[]};
const _noData = 'Bu aralıkta veri yok';
const _noPitchTitle = 'Henüz sahan yok';
const _offlineTitle = 'Bağlantı kurulamadı';
const _serverTitle = 'Bir sorun oluştu';

void main() {
  group('görünüm', () {
    testWidgets('FR-59, FR-60: ayın 1\'inden bugüne bütün sahaların raporu açılır', (tester) async {
      final app = await openReports(tester);
      expect(app.fakeApi.reportQueries, [_thisMonth]);
      expect(tester.valueOf(pitchField), allPitches);
      expect(tester.valueOf(periodField), 'Bu ay');
      expect(
        tester.getTopLeft(tester.selectField(pitchField)).dy,
        tester.getTopLeft(tester.selectField(periodField)).dy,
      );

      expect(find.text('%54'), findsOneWidget);
      expect(find.text('doluluk'), findsOneWidget);
      expect(
        tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox)).widthFactor,
        .54,
      );
      final income = tester.widget<IncomeCard>(find.byType(IncomeCard));
      expect(income.rows.map((row) => (row.name, row.description)), [
        ('Uygulama', '107 rezervasyon, iadeler düşülmüş'),
        ('Telefon', '77 rezervasyon, tesiste ödenir'),
      ]);
      for (final text in [
        'Gelir',
        'Toplam',
        '101.650 TL',
        '69.300,50 TL',
        '170.950,50 TL',
        'Gelir, ödemenin değil maçın tarihine yazılır.',
        'Gün ve saate göre doluluk',
        'yüzde',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('FR-59: bugün, Türkiye\'nin günüdür', (tester) async {
      final app = await startReports(tester);
      Countdown.now = () => DateTime.utc(2026, 12, 31, 21, 30);
      app.fakeApi.reply(200, reportJson());
      await app.go(tester, AppRoutes.reports);
      expect(app.fakeApi.reportQueries, [
        {'from': '2027-01-01', 'to': '2027-01-01'},
      ]);
    });

    for (final (open, booked, closed, note) in [
      (339, 184, 4, "339 açık saatin 184'ü doldu. 4 kapatılmış saat sayılmadı."),
      (1204, 1000, 0, "1.204 açık saatin 1.000'i doldu."),
      (5, 0, 0, '5 açık saatin hiçbiri dolmadı.'),
      (5, 0, 1200, '5 açık saatin hiçbiri dolmadı. 1.200 kapatılmış saat sayılmadı.'),
    ]) {
      testWidgets('FR-59: "$note"', (tester) async {
        await openReports(
          tester,
          report: reportJson({'openHours': open, 'bookedHours': booked, 'closedHours': closed}),
        );
        expect(tester.widget<OccupancyCard>(find.byType(OccupancyCard)).note, note);
      });
    }

    testWidgets('FR-59: tablo yüzdeleri doluluk renkleriyle, saat ve gün sırasıyla yazar', (
      tester,
    ) async {
      await openReports(tester);
      Text textIn(Finder cell) =>
          tester.widget<Text>(find.descendant(of: cell, matching: find.byType(Text)));
      Color? fillOf(Finder cell) =>
          (tester
                      .widget<Container>(
                        find.descendant(of: cell, matching: find.byType(Container)),
                      )
                      .decoration
                  as BoxDecoration?)
              ?.color;

      final midnight = tester.cellsOf(0);
      final evening = tester.cellsOf(1);
      expect(evening.map((cell) => textIn(cell).data), ['0', '20', '21', '60', '61', '81', '100']);
      expect(evening.map(fillOf), [
        _colors.occupancy1,
        _colors.occupancy1,
        _colors.occupancy2,
        _colors.occupancy3,
        _colors.occupancy4,
        _colors.occupancy5,
        _colors.occupancy5,
      ]);
      expect(evening.map((cell) => textIn(cell).style!.color), [
        for (var day = 0; day < 4; day++) _colors.text,
        for (var day = 4; day < 7; day++) _colors.onOccupancyHigh,
      ]);

      expect(midnight.map((cell) => textIn(cell).data), ['–', '–', '–', '–', '40', '41', '80']);
      expect(midnight.map(fillOf), [
        for (var day = 0; day < 4; day++) null,
        _colors.occupancy2,
        _colors.occupancy3,
        _colors.occupancy4,
      ]);
      expect(textIn(midnight.first).style!.color, _colors.hint);

      expect(
        tester.getCenter(find.text('00:00')).dy,
        moreOrLessEquals(tester.getCenter(midnight.first).dy, epsilon: 1),
      );
      expect(
        tester.getCenter(find.text('20:00')).dy,
        moreOrLessEquals(tester.getCenter(evening.first).dy, epsilon: 1),
      );
      for (final (day, name) in [(0, 'Pzt'), (6, 'Paz')]) {
        expect(
          tester.getCenter(find.text(name)).dx,
          moreOrLessEquals(tester.getCenter(evening[day]).dx, epsilon: 1),
        );
      }
      final table = find.byType(OccupancyTable);
      for (final end in ['%0', '%100']) {
        expect(find.descendant(of: table, matching: find.text(end)), findsOneWidget);
      }
    });
  });

  group('seçim', () {
    testWidgets('FR-59: saha seçilince yalnız onun raporu istenir, tarih kalır', (tester) async {
      final app = await openReports(tester);
      app.fakeApi.reply(200, reportJson());
      await tester.select(periodField, 'Son 30 gün');
      await tester.openField(pitchField);
      expect(find.text('Saha seç'), findsOneWidget);
      expect(find.byType(SearchField), findsNothing);
      expect(tester.options, [allPitches, 'A Sahası', 'B Sahası']);

      app.fakeApi.reply(200, reportJson({'occupancyPercent': 70}));
      await tester.choose('B Sahası');
      expect(tester.valueOf(pitchField), 'B Sahası');
      expect(find.text('%70'), findsOneWidget);
      const last30Days = {'from': '2026-11-28', 'to': '2026-12-27'};
      expect(app.fakeApi.reportQueries.last, {...last30Days, 'pitchId': 5});

      app.fakeApi.reply(200, reportJson());
      await tester.select(periodField, 'Bu ay');
      expect(app.fakeApi.reportQueries.last, {..._thisMonth, 'pitchId': 5});

      app.fakeApi.reply(200, reportJson());
      await tester.select(pitchField, allPitches);
      expect(app.fakeApi.reportQueries.last, _thisMonth);
      expect(tester.valueOf(pitchField), allPitches);
    });

    testWidgets('FR-59: hazır tarihler', (tester) async {
      final app = await openReports(tester);
      await tester.openField(periodField);
      expect(find.text('Tarih seç'), findsOneWidget);
      expect(find.byType(SearchField), findsNothing);
      expect(tester.options, ['Bu hafta', 'Bu ay', 'Geçen ay', 'Son 30 gün', customRange]);
      await app.back(tester);

      for (final (option, first, last) in [
        ('Bu hafta', '2026-12-21', '2026-12-27'),
        ('Geçen ay', '2026-11-01', '2026-11-30'),
        ('Son 30 gün', '2026-11-28', '2026-12-27'),
        ('Bu ay', '2026-12-01', '2026-12-27'),
      ]) {
        app.fakeApi.reply(200, reportJson());
        await tester.select(periodField, option);
        expect(app.fakeApi.reportQueries.last, {'from': first, 'to': last});
        expect(tester.valueOf(periodField), option);
      }
    });

    testWidgets('seçim değişince eski rapor kalkar, alanlar yerinde kalır', (tester) async {
      final app = await openReports(tester);
      final top = tester.getTopLeft(tester.selectField(pitchField));
      final answer = app.fakeApi.hold();
      await tester.select(pitchField, 'A Sahası');
      expect(tester.showsSkeleton, isTrue);
      expect(find.byType(OccupancyCard), findsNothing);
      expect(tester.valueOf(pitchField), 'A Sahası');
      expect(tester.isEnabled(pitchField), isTrue);
      expect(tester.isEnabled(periodField), isTrue);
      expect(tester.getTopLeft(tester.selectField(pitchField)), top);

      answer.reply(200, reportJson());
      await tester.pumpAndSettle();
      expect(tester.showsSkeleton, isFalse);
      expect(find.byType(OccupancyCard), findsOneWidget);

      final other = app.fakeApi.hold();
      await tester.select(periodField, 'Geçen ay');
      expect(tester.showsSkeleton, isTrue);
      expect(tester.valueOf(pitchField), 'A Sahası');
      expect(tester.isEnabled(pitchField), isTrue);
      other.offline();
      await tester.pumpAndSettle();
      expect(find.text(_offlineTitle), findsOneWidget);
      expect(tester.isEnabled(pitchField), isTrue);
    });

    testWidgets('aynı seçim ve pencereyi kapatmak istek göndermez', (tester) async {
      final app = await openReports(tester);
      app.fakeApi.reply(200, reportJson());
      await tester.select(pitchField, 'B Sahası');
      await tester.select(pitchField, 'B Sahası');
      await tester.select(periodField, 'Bu ay');
      for (final field in [pitchField, periodField]) {
        await tester.openField(field);
        await app.back(tester);
        expect(find.byType(OptionRow), findsNothing);
      }
      expect(app.fakeApi.reportQueries, hasLength(2));
      expect(tester.valueOf(pitchField), 'B Sahası');
      expect(tester.valueOf(periodField), 'Bu ay');
    });

    testWidgets('tek sahada saha alanı yoktur, tarih tam genişliktedir', (tester) async {
      final app = await openReports(tester, report: reportJson(_onePitch));
      expect(tester.selectField(pitchField), findsNothing);
      expect(tester.getSize(tester.selectField(periodField)).width, 360 - 2 * 18);

      app.fakeApi.reply(200, reportJson(_onePitch));
      await tester.select(periodField, 'Geçen ay');
      expect(app.fakeApi.reportQueries.last, {'from': '2026-11-01', 'to': '2026-11-30'});
    });

    testWidgets('ilk cevaba kadar saha alanı pasiftir', (tester) async {
      final app = await startReports(tester);
      final answer = app.fakeApi.hold();
      await app.go(tester, AppRoutes.reports);
      expect(tester.showsSkeleton, isTrue);
      expect(tester.valueOf(pitchField), allPitches);
      expect(tester.isEnabled(pitchField), isFalse);
      expect(tester.isEnabled(periodField), isTrue);

      answer.reply(200, reportJson());
      await tester.pumpAndSettle();
      expect(tester.isEnabled(pitchField), isTrue);
    });

    testWidgets('geç gelen eski cevap yazılmaz', (tester) async {
      final app = await openReports(tester);
      final older = app.fakeApi.hold();
      await tester.select(periodField, 'Geçen ay');
      final newer = app.fakeApi.hold();
      await tester.select(periodField, 'Bu hafta');

      newer.reply(200, reportJson({'occupancyPercent': 11}));
      await tester.pumpAndSettle();
      older.reply(200, reportJson({'occupancyPercent': 99}));
      await tester.pumpAndSettle();
      expect(find.text('%11'), findsOneWidget);
      expect(find.text('%99'), findsNothing);
    });
  });

  group('durumlar', () {
    testWidgets('FR-64: hatada alanlar kalır, tarih değiştirilebilir', (tester) async {
      final app = await startReports(tester);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.reports);
      expect(find.text(_offlineTitle), findsOneWidget);
      expect(tester.isEnabled(pitchField), isFalse);

      app.fakeApi.reply(500);
      await tester.select(periodField, 'Bu hafta');
      expect(find.text(_serverTitle), findsOneWidget);
      expect(tester.valueOf(periodField), 'Bu hafta');

      app.fakeApi.reply(200, reportJson());
      await tester.submit('Yeniden dene');
      expect(find.byType(OccupancyCard), findsOneWidget);
      expect(app.fakeApi.reportQueries.last, {'from': '2026-12-21', 'to': '2026-12-27'});

      app.fakeApi.reply(200, reportJson()..remove('totalIncome'));
      await tester.select(pitchField, 'A Sahası');
      expect(find.text(_serverTitle), findsOneWidget);
      expect(tester.isEnabled(pitchField), isTrue);

      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.select(pitchField, 'B Sahası');
      expect(find.text(_serverTitle), findsOneWidget);
    });

    testWidgets('FR-64: açık saat yoksa alanlar kalır', (tester) async {
      final app = await openReports(tester, report: emptyReportJson());
      expect(find.text(_noData), findsOneWidget);
      expect(
        find.text('Saha bu tarihlerde açık değildi. Başka bir tarih veya saha seç.'),
        findsOneWidget,
      );
      expect(find.byIcon(LucideIcons.chartColumn), findsWidgets);
      expect(find.byType(IncomeCard), findsNothing);

      app.fakeApi.reply(200, reportJson());
      await tester.select(pitchField, 'A Sahası');
      expect(find.byType(OccupancyCard), findsOneWidget);
    });

    testWidgets('FR-64: sahasız işletmede alan yoktur; saha eklenip dönülünce gelir', (
      tester,
    ) async {
      final app = await openReports(tester, report: emptyReportJson(_noPitches));
      expect(find.text(_noPitchTitle), findsOneWidget);
      expect(
        find.text('Saha ekleyip rezervasyon alınca doluluk ve gelir burada görünür.'),
        findsOneWidget,
      );
      expect(tester.selectField(pitchField), findsNothing);
      expect(tester.selectField(periodField), findsNothing);

      await app.go(tester, AppRoutes.calendar);
      app.fakeApi.reply(200, emptyReportJson(_onePitch));
      await app.go(tester, AppRoutes.reports);
      expect(find.text(_noPitchTitle), findsNothing);
      expect(find.text(_noData), findsOneWidget);
      expect(tester.selectField(periodField), findsOneWidget);
    });

    testWidgets('kaydırınca alanlar kayar, başlık kalır', (tester) async {
      await openReports(tester, size: const Size(360, 560));
      final header = tester.getRect(find.byType(MainHeader));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -220));
      await tester.pumpAndSettle();
      expect(tester.reportScroll.pixels, greaterThan(100));
      expect(tester.selectField(periodField).hitTestable(), findsNothing);
      expect(tester.getRect(find.byType(MainHeader)), header);
    });

    testWidgets('dönünce iskelet çıkmaz; seçimler, kaydırma yeri ve eski rapor kalır', (
      tester,
    ) async {
      final app = await openReports(tester, size: const Size(360, 560));
      app.fakeApi.reply(200, reportJson());
      await tester.select(pitchField, 'B Sahası');
      app.fakeApi.reply(200, reportJson());
      await tester.select(periodField, 'Bu hafta');
      // Doluluk kartının ucu ekranda kalır.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -100));
      await tester.pumpAndSettle();
      final scrolled = tester.reportScroll.pixels;
      expect(scrolled, greaterThan(0));

      await app.go(tester, AppRoutes.calendar);
      setToday(2026, 12, 28);
      final answer = app.fakeApi.hold();
      await app.go(tester, AppRoutes.reports);
      expect(tester.showsSkeleton, isFalse);
      expect(find.text('%54'), findsOneWidget);
      answer.reply(200, reportJson({'occupancyPercent': 60}));
      await tester.pumpAndSettle();
      expect(find.text('%60'), findsOneWidget);
      expect(tester.reportScroll.pixels, scrolled);
      expect(app.fakeApi.reportQueries.last, {
        'from': '2026-12-28',
        'to': '2026-12-28',
        'pitchId': 5,
      });

      await app.go(tester, AppRoutes.calendar);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.reports);
      expect(find.text('%60'), findsOneWidget);
      expect(find.text(_offlineTitle), findsNothing);
      tester.reportScroll.jumpTo(0);
      await tester.pumpAndSettle();
      expect(tester.valueOf(pitchField), 'B Sahası');
      expect(tester.valueOf(periodField), 'Bu hafta');
    });
  });

  for (final visitor in Visitor.values.where((visitor) => visitor != Visitor.owner)) {
    testWidgets('FR-10: ${visitor.name} Raporlar\'ı açamaz', (tester) async {
      final app = visitor == Visitor.guest
          ? TestApp()
          : await startReports(tester, visitor: visitor);
      if (visitor == Visitor.guest) await app.pump(tester);
      await app.go(tester, AppRoutes.reports);
      expect(app.location, isNot(AppRoutes.reports));
      expect(app.fakeApi.reportQueries, isEmpty);
    });
  }
}
