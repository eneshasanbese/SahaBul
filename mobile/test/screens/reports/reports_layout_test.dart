import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/report/occupancy_table.dart';

import '../../support/form_tester.dart';
import '../../support/report_screen.dart';
import '../../support/screen.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(97, 'ğ');

final _pitches = {
  'pitches': [
    {'id': 1, 'name': _longName},
    pitchB,
  ],
};

/// En uzun yazılar, 10 haneli tutarlar ve 24 satır.
final _fullReport = reportJson({
  ..._pitches,
  'openHours': 43800,
  'bookedHours': 43800,
  'closedHours': 12000,
  'occupancyPercent': 100,
  'appBookings': 21900,
  'appIncome': 4938271605.25,
  'phoneBookings': 21900,
  'phoneIncome': 4938271605.3,
  'totalIncome': 9876543210.55,
  'occupancy': [
    for (var hour = 0; hour < 24; hour++)
      {
        'hour': hour,
        'percents': [100, 100, null, 88, 100, 0, 100],
      },
  ],
});

/// Ekranı ve üç penceresini açar. Taşma, Flutter'ın hatası olarak testi kendiliğinden
/// düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema '
          'taşma vermez',
          (tester) async {
            final app = await startReports(tester, size: size, textScale: textScale);
            setToday(2027, 1, 31);
            setSystemBars(tester, top: 24, bottom: 16);
            await app.theme.select(theme);
            app.fakeApi.reply(200, _fullReport);
            await app.go(tester, AppRoutes.reports);
            _expectWholeTable(tester, textScale: textScale);
            await _sheets(tester, app, size.height);
            await _states(tester, app);
          },
        );
      }
    }
  }
}

/// Satıra bölünmeyen yazı sığmazsa hata vermeden kesilir; bu yüzden ayrıca bakılır.
void _expectWholeTable(WidgetTester tester, {required double textScale}) {
  final table = find.byType(OccupancyTable, skipOffstage: false);
  final texts = find.descendant(
    of: table,
    matching: find.byType(RichText, skipOffstage: false),
    skipOffstage: false,
  );
  final paragraphs = tester.renderObjectList<RenderParagraph>(texts).toList();
  expect(paragraphs.length, greaterThan(24 * 8));
  for (final paragraph in paragraphs) {
    expect(
      paragraph.getMaxIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(paragraph.constraints.maxWidth + 0.1),
      reason: paragraph.text.toPlainText(),
    );
  }

  double left(Finder finder) => tester.getTopLeft(finder).dx;
  final hourColumn =
      left(find.byType(OccupancyCell, skipOffstage: false).first) -
      left(find.text('00:00', skipOffstage: false));
  expect(hourColumn, textScale > 1 ? greaterThan(36) : 36);
}

Future<void> _sheets(WidgetTester tester, TestApp app, double height) async {
  app.fakeApi.reply(200, _fullReport);
  await tester.select(pitchField, _longName);

  await tester.openRange();
  await tester.tapMonthArrow(LucideIcons.chevronLeft);
  await tester.tapDay(28);
  await tester.tapMonthArrow(LucideIcons.chevronRight);
  await tester.tapDay(5);
  expect(tester.getRect(tester.button(applyRange)).bottom, lessThanOrEqualTo(height));
  app.fakeApi.reply(200, _fullReport);
  await tester.submit(applyRange);
  expect(tester.valueOf(periodField), '28 Ara 2026 – 5 Oca 2027');
}

/// Boş, yükleniyor ve hata; sonra raporun sonuna kaydırır.
Future<void> _states(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(200, emptyReportJson(_pitches));
  await tester.select(periodField, 'Bu ay');
  expect(find.text('Bu aralıkta veri yok', skipOffstage: false), findsOneWidget);

  final answer = app.fakeApi.hold();
  await tester.select(periodField, 'Bu hafta');
  expect(tester.showsSkeleton, isTrue);
  answer.offline();
  await tester.pumpAndSettle();
  await tester.ensureVisible(tester.button('Yeniden dene'));
  await tester.pumpAndSettle();
  app.fakeApi.reply(200, _fullReport);
  await tester.submit('Yeniden dene');

  tester.reportScroll.jumpTo(tester.reportScroll.maxScrollExtent);
  await tester.pumpAndSettle();
  expect(find.text('%100').hitTestable(), findsOneWidget);
}
