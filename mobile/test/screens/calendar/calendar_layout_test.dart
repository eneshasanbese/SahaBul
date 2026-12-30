import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/screens/calendar/slot_list.dart';
import 'package:sahabul/widgets/calendar/slot_row.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/calendar_json.dart';
import '../../support/calendar_screen.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(100, 'ğ');

/// Takvim'i ve pencerelerini uzun adla, klavye kapalı ve açıkken açar. Taşma,
/// Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final description =
            '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema taşma vermez';

        Future<TestApp> start(
          WidgetTester tester,
          Visitor visitor, {
          bool ownerSuspended = false,
          Map<String, dynamic>? day,
        }) async {
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          final app = await startCalendar(tester, visitor);
          await app.theme.select(theme);
          app.fakeApi
            ..when(
              'GET',
              visitor == Visitor.admin ? adminPath : businessPath,
              200,
              calendarJson(
                businessName: _longName,
                pitches: [_longName, 'B Sahası'],
                ownerSuspended: ownerSuspended,
              ),
            )
            ..reply(200, day ?? _day);
          await showCalendar(tester, app, visitor);
          return app;
        }

        testWidgets('FR-65: Takvim $description', (tester) async {
          final app = await start(tester, Visitor.owner);
          await _phoneBooking(tester, app);
          await _close(tester, app);
          await _reopen(tester, app);
          app.fakeApi.offline();
          await tester.tap(find.text('B Sahası', skipOffstage: false), warnIfMissed: false);
          await tester.pumpAndSettle();
        });

        testWidgets('FR-65: askıda $description', (tester) async {
          final app = await start(tester, Visitor.employee, ownerSuspended: true);
          expect(find.byType(SlotRow), findsWidgets);
          expect(tester.getSize(find.byType(SlotList)).height, greaterThan(52));
          app.fakeApi.reply(200, calendarDayJson(slots: [], hoursEntered: false));
          await app.reopen(tester);
          expect(find.byType(SlotRow), findsNothing);
        });

        testWidgets('FR-65: yöneticide $description', (tester) async {
          await start(tester, Visitor.admin);
          expect(find.byType(SlotRow), findsWidgets);
        });
      }
    }
  }
}

final _day = calendarDayJson(
  slots: slotsJson(
    changes: {
      18: {'customerName': _longName, 'price': 12345678.5},
      22: {'closedByName': _longName},
    },
  ),
);

Future<void> _phoneBooking(WidgetTester tester, TestApp app) async {
  await tester.tapSlot(20);
  await _tap(tester, find.text('Telefon rezervasyonu gir'));
  await tester.submit('Rezervasyonu kaydet');
  // Klavye açılınca alttaki hareket çubuğunun boşluğu kalkar.
  final bars = tester.view.padding;
  tester.view
    ..viewInsets = FakeViewPadding(bottom: tester.view.physicalSize.height * 0.45)
    ..padding = const FakeViewPadding(top: 24);
  await tester.pumpAndSettle();
  await tester.enter('Müşterinin adı soyadı', _longName);
  await tester.enter('Müşterinin telefonu', '5550000009');
  app.fakeApi.error('SLOT_TAKEN', status: 409);
  await tester.submit('Rezervasyonu kaydet');
  tester.view
    ..viewInsets = FakeViewPadding.zero
    ..padding = FakeViewPadding(top: bars.top, bottom: bars.bottom);
  await tester.pumpAndSettle();
  app.fakeApi.reply(200, _day);
  await app.back(tester);
  expect(find.byType(SheetFrame), findsNothing);
}

Future<void> _close(WidgetTester tester, TestApp app) async {
  await tester.tapSlot(20);
  await _tap(tester, find.text('Saati kapat'));
  await _tap(tester, find.widgetWithText(SelectField, 'Bitiş'));
  await _tap(tester, find.widgetWithText(OptionRow, '00:00'));
  app.fakeApi.offline();
  await tester.submit('Kapat');
  app.fakeApi
    ..reply(409, {'code': 'PITCH_HAS_BOOKINGS', 'conflicts': conflictsJson})
    ..reply(200, _day);
  await tester.submit('Kapat');
  expect(find.text('Saatler kapatılamadı'), findsOneWidget);
  await tester.submit('Tamam');
}

Future<void> _reopen(WidgetTester tester, TestApp app) async {
  await tester.tapSlot(22);
  app.fakeApi
    ..error('SLOT_NOT_BOOKABLE', status: 409)
    ..reply(200, _day);
  await tester.submit('Saati aç');
  expect(find.byType(SnackBar), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
