import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/fields/month_calendar.dart';
import 'package:sahabul/widgets/report/occupancy_table.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/text/note_text.dart';

import 'fake_api.dart';
import 'screen.dart';
import 'search_screen.dart';
import 'test_app.dart';

const reportPath = '/api/business/report';
const pitchField = 'Saha';
const periodField = 'Tarih';
const allPitches = 'Bütün sahalar';
const customRange = 'Aralık seç';
const applyRange = 'Uygula';

const pitchA = {'id': 4, 'name': 'A Sahası'};
const pitchB = {'id': 5, 'name': 'B Sahası'};

/// Backend'in `ReportResponse` cevabı; [changes] alanları değiştirir.
Map<String, dynamic> reportJson([Map<String, dynamic> changes = const {}]) => {
  'pitches': [pitchA, pitchB],
  'openHours': 339,
  'bookedHours': 184,
  'closedHours': 4,
  'occupancyPercent': 54,
  'appBookings': 107,
  'appIncome': 101650,
  'phoneBookings': 77,
  'phoneIncome': 69300.5,
  'totalIncome': 170950.5,
  'occupancy': [
    {
      'hour': 0,
      'percents': [null, null, null, null, 40, 41, 80],
    },
    {
      'hour': 20,
      'percents': [0, 20, 21, 60, 61, 81, 100],
    },
  ],
  ...changes,
};

/// Açık saati olmayan aralık.
Map<String, dynamic> emptyReportJson([Map<String, dynamic> changes = const {}]) => reportJson({
  'openHours': 0,
  'bookedHours': 0,
  'closedHours': 0,
  'occupancyPercent': null,
  'appBookings': 0,
  'appIncome': 0,
  'phoneBookings': 0,
  'phoneIncome': 0,
  'totalIncome': 0,
  'occupancy': <Object>[],
  ...changes,
});

/// Telefonun saati Türkiye'de [day] günü öğlendir.
void setToday(int year, int month, int day) =>
    Countdown.now = () => DateTime.utc(year, month, day, 9);

/// Yalnız Raporlar gerçektir, açılmamıştır. Bugün 27 Aralık 2026 pazardır.
Future<TestApp> startReports(
  WidgetTester tester, {
  Visitor visitor = Visitor.owner,
  Size size = const Size(360, 1000),
  double textScale = 1,
}) async {
  setScreen(tester, size, textScale: textScale);
  setToday(2026, 12, 27);
  addTearDown(resetTime);
  final app = TestApp(screens: {AppRoutes.reports: screenBuilders[AppRoutes.reports]!});
  await app.pump(tester);
  await app.logIn(tester, visitor);
  return app;
}

/// Raporlar'ı [report] ile açar.
Future<TestApp> openReports(
  WidgetTester tester, {
  Map<String, dynamic>? report,
  Size size = const Size(360, 1000),
}) async {
  final app = await startReports(tester, size: size);
  app.fakeApi.reply(200, report ?? reportJson());
  await app.go(tester, AppRoutes.reports);
  return app;
}

extension ReportRequests on FakeApi {
  /// Gönderilen rapor isteklerinin parametreleri.
  List<Map<String, dynamic>> get reportQueries => [
    for (final request in requests)
      if (request.path == reportPath) request.query,
  ];
}

extension ReportTester on WidgetTester {
  bool get showsSkeleton => find.byType(SkeletonBox).evaluate().isNotEmpty;

  ScrollPosition get reportScroll => state<ScrollableState>(
    find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
  ).position;

  /// Tablonun [row]. satırı, pazartesiden pazara.
  List<Finder> cellsOf(int row) => [
    for (var day = 0; day < DateTime.daysPerWeek; day++)
      find.byType(OccupancyCell).at(row * DateTime.daysPerWeek + day),
  ];

  /// Aralık seç penceresinin notu.
  String get rangeNote => widget<NoteText>(
    find.descendant(of: find.byType(BottomSheet), matching: find.byType(NoteText)),
  ).text;

  Future<void> openRange() => select(periodField, customRange);

  Finder dayOf(int day) =>
      find.descendant(of: find.byType(MonthCalendar), matching: find.text('$day'));

  Future<void> tapDay(int day) async {
    await ensureVisible(dayOf(day));
    await pumpAndSettle();
    await tap(dayOf(day), warnIfMissed: false);
    await pumpAndSettle();
  }

  /// Takvimin oku; [arrow] geri veya ileridir.
  Future<void> tapMonthArrow(IconData arrow) async {
    final icon = find.descendant(of: find.byType(MonthCalendar), matching: find.byIcon(arrow));
    await ensureVisible(icon);
    await pumpAndSettle();
    await tap(icon, warnIfMissed: false);
    await pumpAndSettle();
  }
}
