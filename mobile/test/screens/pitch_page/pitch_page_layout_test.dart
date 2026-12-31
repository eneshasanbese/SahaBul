import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/bars/bottom_panel.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/pitch/photo_header.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/text/centered_line.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import '../../support/pitch_page_screen.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');

final _review = {
  'id': 1,
  'authorName': _longName,
  'createdAt': '2025-12-20T09:00:00Z',
  'rating': 5,
  'comment': _longName * 3,
  'replies': [
    {
      'id': 2,
      'authorName': _longName,
      'businessReply': true,
      'createdAt': '2025-12-21T08:00:00Z',
      'text': _longName * 3,
      'complainable': true,
      'complained': false,
    },
  ],
  'complainable': true,
  'complained': false,
};

final _longPitch = pitchPageJson({
  'businessName': _longName,
  'name': _longName,
  'description': _longName * 5,
  'address': _longName,
  'districtName': _longName,
  'provinceName': _longName,
  'prices': {
    'weekdayDay': 99999999.5,
    'weekdayEvening': 99999999.5,
    'weekendDay': 99999999.5,
    'weekendEvening': 99999999.5,
    'eveningStartHour': 18,
  },
  'photoIds': [1, 2, 3, 4, 5],
  'reviewCount': 12345678,
  'latestReviews': [_review, _review],
});

/// Saha sayfasını, penceresini, iskeletini ve hatalarını uzun adla ve 24 saatle açar.
/// Taşma, Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('FR-65: Saha sayfası ${size.width} × ${size.height}, $textScale kat yazı, '
            '${theme.name} tema taşma vermez', (tester) async {
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          final app = pitchPageApp();
          await app.theme.select(theme);
          await app.pump(tester);
          app.fakeApi.when('GET', pitchPath, 200, _longPitch);
          final slots = app.fakeApi.hold();
          app.router.router.push('/pitches/4?date=2026-12-27&hour=21');
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(find.byType(PhotoHeader), findsOneWidget);

          slots.reply(
            200,
            daySlotsJson(
              day: 27,
              slots: [
                for (var hour = 0; hour < 24; hour++)
                  slotJson(27, hour, available: hour.isOdd, price: 99999999.5),
              ],
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.getTopLeft(find.bySemanticsLabel('Geri')).dy, greaterThan(24));

          await _scrollToEnd(tester);
          await _sheet(tester, app);
          await _errors(tester, app);
        });
      }
    }
  }
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(find.byType(PhotoHeader), const Offset(0, -400));
  await tester.pumpAndSettle();
  expect(find.byType(InnerHeader), findsOneWidget);
  final position = Scrollable.of(tester.element(find.text('Yorumlar'))).position;
  position.jumpTo(position.maxScrollExtent);
  await tester.pumpAndSettle();
  expect(
    tester.getBottomLeft(find.byType(CenteredLine)).dy,
    lessThan(tester.getTopLeft(find.byType(BottomPanel)).dy),
  );
}

Future<void> _sheet(WidgetTester tester, TestApp app) async {
  await tester.tapReserve();
  expect(
    find.descendant(of: find.byType(SheetFrame), matching: find.byType(PrimaryButton)),
    findsOneWidget,
  );
  await app.back(tester);
}

/// Yenilemede saatler gelmez, sonra saha yayından kalkar.
Future<void> _errors(WidgetTester tester, TestApp app) async {
  app.fakeApi.offline();
  await tester.tapDay(28);
  expect(find.textContaining('Bağlantı kurulamadı.', findRichText: true), findsOneWidget);
  app.fakeApi
    ..when('GET', pitchPath, 404, {'status': 404, 'code': 'NOT_FOUND', 'fieldErrors': <Object>[]})
    ..reply(200, daySlotsJson(day: 28, closed: true, slots: []));
  await app.reopen(tester);
  expect(find.text('Saha şu an yayında değil'), findsOneWidget);
}
