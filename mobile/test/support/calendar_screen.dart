import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/calendar/slot_row.dart';

import 'calendar_json.dart';
import 'screen.dart';
import 'test_app.dart';

const businessPath = '/api/business/calendar';
const adminPath = '/api/admin/businesses/5/calendar';
const dayPath = '/api/pitches/4/calendar';
const closuresPath = '/api/business/pitches/4/closures';
const phoneBookingsPath = '/api/business/pitches/4/phone-bookings';

/// Takvim'i 26 Aralık 2026 cumartesi 17:30'da açar ve isteklerin kaydını boşaltır.
///
/// [business], sahalar her istendiğinde gelen cevaptır; günün cevabı bir kez verilir.
Future<TestApp> openCalendar(
  WidgetTester tester, {
  Visitor visitor = Visitor.owner,
  Map<String, dynamic>? business,
  Map<String, dynamic>? day,
  Size size = const Size(360, 1400),
}) async {
  setScreen(tester, size);
  final app = await startCalendar(tester, visitor);
  app.fakeApi
    ..when(
      'GET',
      visitor == Visitor.admin ? adminPath : businessPath,
      200,
      business ?? calendarJson(),
    )
    ..reply(200, day ?? calendarDayJson());
  await showCalendar(tester, app, visitor);
  app.fakeApi.requests.clear();
  return app;
}

/// Uygulamayı girişsiz başlatır; Takvim'in cevapları bundan sonra hazırlanır.
Future<TestApp> startCalendar(WidgetTester tester, Visitor visitor) async {
  Countdown.now = () => DateTime.utc(2026, 12, 26, 14, 30);
  addTearDown(() => Countdown.now = DateTime.now);
  final app = TestApp(
    // Yöneticinin ilk ekranı İşletmeler'dir, dolu saat Rezervasyon ayrıntısını açar;
    // onların istekleri beklenmez.
    screens: {...screenBuilders}
      ..remove(AppRoutes.businesses)
      ..remove(bookingDetailPath),
  );
  await app.pump(tester);
  return app;
}

/// Kişiyi içeri alır; Takvim sahibin ve çalışanın ilk ekranıdır.
Future<void> showCalendar(WidgetTester tester, TestApp app, Visitor visitor) async {
  await app.logIn(tester, visitor);
  if (visitor == Visitor.admin) await app.push(tester, AppRoutes.businessCalendar(5));
}

Finder slotRow(int hour) => find.byWidgetPredicate(
  (widget) => widget is SlotRow && widget.slot.hour == hour,
  description: '$hour:00 satırı',
);

extension CalendarTester on WidgetTester {
  /// Saatin satırındaki yazılar, soldan sağa: saat, başlık, açıklama, tür.
  List<String> slotTexts(int hour) => [
    for (final text in widgetList<Text>(
      find.descendant(of: slotRow(hour), matching: find.byType(Text)),
    ))
      text.data!,
  ];

  Future<void> tapSlot(int hour) async {
    await ensureVisible(slotRow(hour));
    await pumpAndSettle();
    await tap(slotRow(hour));
    await pumpAndSettle();
  }
}
