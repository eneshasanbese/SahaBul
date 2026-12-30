import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import 'pitch_json.dart';
import 'screen.dart';
import 'test_app.dart';
import 'working_hours_json.dart';

/// Bir sahanın adresi.
const pitchPath = '/api/business/pitches/9';

const hoursPath = '$pitchPath/working-hours';

/// Saha düzenle'yi ilk ekranın üstünde açar ve isteklerin kaydını boşaltır.
///
/// [hours], çalışma saatleri her istendiğinde gelen cevaptır.
Future<TestApp> openPitch(
  WidgetTester tester, {
  Visitor visitor = Visitor.owner,
  Map<String, dynamic> pitch = const {},
  Map<String, dynamic>? hours,
  String? tab,
  Size size = const Size(360, 1400),
}) async {
  setScreen(tester, size);
  final app = TestApp(screens: screenBuilders);
  await app.pump(tester);
  await app.logIn(tester, visitor);
  app.fakeApi
    ..when('GET', hoursPath, 200, hours ?? workingHoursJson())
    ..reply(200, pitchDetailJson(pitch));
  await app.push(tester, AppRoutes.editPitch(9, tab: tab));
  expect('${app.fakeApi.requests.first}', 'GET $pitchPath');
  app.fakeApi.requests.clear();
  return app;
}

extension PitchTester on WidgetTester {
  Finder tab(String label) => find.descendant(of: find.byType(AppTabs), matching: find.text(label));

  /// [of] verilirse yazının içinde bulunduğu o türdeki bileşene dokunur.
  Future<void> tapText(String text, {Type? of}) async {
    await tap(of == null ? find.text(text) : find.widgetWithText(of, text));
    await pumpAndSettle();
  }

  /// İşaret döndüğü için durulmayan ekranı bir an ilerletir.
  Future<void> pumpBusy() async {
    await pump();
    await pump(const Duration(milliseconds: 400));
  }
}
