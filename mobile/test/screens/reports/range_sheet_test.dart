import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/fields/month_calendar.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';

import '../../support/form_tester.dart';
import '../../support/report_screen.dart';
import '../../support/search_screen.dart';

const _colors = AppColors.light;

void main() {
  /// Takvimde günün zemini.
  Color? fillOf(WidgetTester tester, int day) =>
      (tester
                  .widget<Ink>(
                    find.ancestor(of: tester.dayOf(day), matching: find.byType(Ink)).first,
                  )
                  .decoration!
              as BoxDecoration)
          .color;

  testWidgets('FR-59: geçerli aralık seçili, son gününün ayıyla açılır', (tester) async {
    final app = await openReports(tester);
    await tester.openRange();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text(customRange), findsOneWidget);
    expect(app.fakeApi.reportQueries, hasLength(1));

    expect(tester.rangeNote, '1 Aralık – 27 Aralık');
    expect(find.text('Aralık 2026'), findsOneWidget);
    expect(
      [
        for (final day in [1, 2, 26, 27, 28]) fillOf(tester, day),
      ],
      [_colors.primary, _colors.infoBox, _colors.infoBox, _colors.primary, null],
    );
  });

  testWidgets('FR-59: önce başlangıca, sonra bitişe dokunulur', (tester) async {
    final app = await openReports(tester);
    await tester.openRange();
    for (final (day, note) in [
      (10, '10 Aralık'),
      (5, '5 Aralık'),
      (24, '5 Aralık – 24 Aralık'),
      (8, '8 Aralık'),
      (27, '8 Aralık – 27 Aralık'),
    ]) {
      await tester.tapDay(day);
      expect(tester.rangeNote, note);
    }

    await tester.tapDay(28);
    expect(tester.rangeNote, '8 Aralık – 27 Aralık', reason: 'yarın');
    await tester.tapMonthArrow(LucideIcons.chevronRight);
    expect(find.text('Aralık 2026'), findsOneWidget, reason: 'gelecek ay');

    app.fakeApi.reply(200, reportJson());
    await tester.submit(applyRange);
    expect(find.byType(BottomSheet), findsNothing);
    expect(app.fakeApi.reportQueries.last, {'from': '2026-12-08', 'to': '2026-12-27'});
    expect(tester.valueOf(periodField), '8–27 Aralık');
  });

  testWidgets('FR-59: iki aya yayılan aralık', (tester) async {
    final app = await openReports(tester);
    await tester.openRange();
    await tester.tapMonthArrow(LucideIcons.chevronLeft);
    await tester.tapDay(28);
    await tester.tapMonthArrow(LucideIcons.chevronRight);
    await tester.tapDay(24);
    app.fakeApi.reply(200, reportJson());
    await tester.submit(applyRange);
    expect(app.fakeApi.reportQueries.last, {'from': '2026-11-28', 'to': '2026-12-24'});
    expect(tester.valueOf(periodField), '28 Kas – 24 Ara');

    await tester.openRange();
    expect(tester.rangeNote, '28 Kasım – 24 Aralık');
    expect(find.text('Aralık 2026'), findsOneWidget);
  });

  testWidgets('FR-59: iki yıla yayılan aralık', (tester) async {
    final app = await openReports(tester);
    setToday(2027, 1, 10);
    app.fakeApi.reply(200, reportJson());
    await tester.select(periodField, 'Geçen ay');
    await tester.openRange();
    expect(tester.rangeNote, '1 Aralık 2026 – 31 Aralık 2026');
    expect(find.text('Aralık 2026'), findsOneWidget);

    await tester.tapDay(28);
    await tester.tapMonthArrow(LucideIcons.chevronRight);
    await tester.tapDay(5);
    app.fakeApi.reply(200, reportJson());
    await tester.submit(applyRange);
    expect(app.fakeApi.reportQueries.last, {'from': '2026-12-28', 'to': '2027-01-05'});
    expect(tester.valueOf(periodField), '28 Ara 2026 – 5 Oca 2027');
  });

  testWidgets('FR-59: yalnız başlangıçla o gün istenir, sonraki dokunuş yeni başlangıçtır', (
    tester,
  ) async {
    final app = await openReports(tester);
    await tester.openRange();
    await tester.tapDay(10);
    app.fakeApi.reply(200, reportJson());
    await tester.submit(applyRange);
    expect(app.fakeApi.reportQueries.last, {'from': '2026-12-10', 'to': '2026-12-10'});
    expect(tester.valueOf(periodField), '10 Aralık');

    await tester.openRange();
    expect(tester.rangeNote, '10 Aralık');
    await tester.tapDay(14);
    expect(tester.rangeNote, '14 Aralık');
  });

  testWidgets('kapatmak ve aynı aralığı uygulamak istek göndermez', (tester) async {
    final app = await openReports(tester);
    await tester.openRange();
    await tester.tapDay(10);
    await app.back(tester);
    expect(find.byType(MonthCalendar), findsNothing);
    expect(tester.valueOf(periodField), 'Bu ay');
    expect(app.fakeApi.reportQueries, hasLength(1));

    app.fakeApi.reply(200, reportJson());
    await tester.openRange();
    await tester.tapDay(10);
    await tester.tapDay(12);
    await tester.submit(applyRange);
    await tester.openRange();
    await tester.submit(applyRange);
    expect(app.fakeApi.reportQueries, hasLength(2));
    expect(tester.valueOf(periodField), '10–12 Aralık');
  });

  testWidgets('Tarih seç ve Saha seç\'te geçerli seçenek seçilidir', (tester) async {
    List<String> selected() => [
      for (final row in tester.widgetList<OptionRow>(find.byType(OptionRow)))
        if (row.selected) row.text,
    ];

    final app = await openReports(tester);
    await tester.openField(pitchField);
    expect(selected(), [allPitches]);
    app.fakeApi.reply(200, reportJson());
    await tester.choose('B Sahası');
    await tester.openField(pitchField);
    expect(selected(), ['B Sahası']);
    await app.back(tester);

    await tester.openField(periodField);
    expect(selected(), ['Bu ay']);
    await tester.choose(customRange);
    await tester.tapDay(2);
    app.fakeApi.reply(200, reportJson());
    await tester.submit(applyRange);
    await tester.openField(periodField);
    expect(selected(), [customRange]);
  });
}
