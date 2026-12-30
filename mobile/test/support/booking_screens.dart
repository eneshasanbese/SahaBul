import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/info_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/fields/star_picker.dart';

import 'screen.dart';
import 'test_app.dart';

const bookingsPath = '/api/bookings';
const bookingPath = '/api/bookings/40';
const cancelPath = '$bookingPath/cancel';
const reviewPath = '$bookingPath/review';
const staffCancelPath = '$bookingPath/staff-cancel';
const cancelRow = 'Rezervasyonu iptal et';
const cancelButton = 'İptal et';

/// Yalnız iki rezervasyon ekranı gerçektir. Bugün 26 Aralık 2026 cumartesidir.
Future<TestApp> startBookings(
  WidgetTester tester, {
  Visitor visitor = Visitor.player,
  Size size = const Size(360, 1000),
}) async {
  setScreen(tester, size);
  Countdown.now = () => DateTime.utc(2026, 12, 26, 9);
  addTearDown(() => Countdown.now = DateTime.now);
  final app = TestApp(
    screens: {
      for (final path in const [AppRoutes.bookings, bookingDetailPath]) path: screenBuilders[path]!,
    },
  );
  await app.pump(tester);
  await app.logIn(tester, visitor);
  return app;
}

/// Rezervasyon ayrıntısını [visitor]'ın ilk ekranının üstünde açar, isteklerin
/// kaydını boşaltır.
Future<TestApp> openBooking(
  WidgetTester tester,
  Map<String, dynamic> booking, {
  Visitor visitor = Visitor.player,
  Size size = const Size(360, 1000),
}) async {
  final app = await startBookings(tester, visitor: visitor, size: size);
  app.fakeApi.reply(200, booking);
  await app.push(tester, AppRoutes.booking(40));
  app.fakeApi.requests.clear();
  return app;
}

extension BookingTester on WidgetTester {
  /// Ayrıntıdaki durum etiketi.
  (String, StatusTone) get status {
    final tag = widget<StatusTag>(find.byType(StatusTag));
    return (tag.text, tag.tone);
  }

  /// Bilgi kartlarındaki etiketler ve değerler; her kart ayrı listedir.
  List<List<(String, String)>> get info => [
    for (final card in widgetList<InfoCard>(find.byType(InfoCard)))
      [for (final item in card.items) (item.label, item.value)],
  ];

  List<String> get rows => [for (final row in widgetList<AppRow>(find.byType(AppRow))) row.text];

  StarPicker get starPicker => widget<StarPicker>(find.byType(StarPicker));

  Future<void> tapStar(int star) async {
    await tap(find.bySemanticsLabel('$star puan'));
    await pump();
  }

  Future<void> tapRow(String label) async {
    await ensureVisible(find.widgetWithText(AppRow, label));
    await pumpAndSettle();
    await tap(find.widgetWithText(AppRow, label));
    await pumpAndSettle();
  }
}
