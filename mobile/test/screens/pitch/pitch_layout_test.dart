import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/services/photo_picker.dart';
import 'package:sahabul/widgets/fields/month_calendar.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/pitch/day_hours_row.dart';
import 'package:sahabul/widgets/pitch/photo_grid.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';

import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/pitch_screen.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';
import '../../support/working_hours_json.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(100, 'ğ');

/// Üç ekranı ve pencerelerini uzun adla, klavye kapalı ve açıkken açar. Taşma,
/// Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  final realPick = PhotoPicker.pick;
  tearDown(() => PhotoPicker.pick = realPick);

  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final description =
            '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema taşma vermez';

        Future<TestApp> start(WidgetTester tester, Visitor visitor) async {
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          final app = TestApp(screens: screenBuilders);
          await app.theme.select(theme);
          await app.pump(tester);
          await app.logIn(tester, visitor);
          return app;
        }

        testWidgets('FR-65: Sahalar ve yeni saha $description', (tester) async {
          final app = await start(tester, Visitor.owner);
          await _list(tester, app);
          await _newPitch(tester, app);
        });

        testWidgets('FR-65: Saha düzenle $description', (tester) async {
          await _edit(tester, await start(tester, Visitor.owner));
        });

        testWidgets('FR-65: Çalışma saatleri $description', (tester) async {
          await _hours(tester, await start(tester, Visitor.owner));
        });

        testWidgets('FR-65: Fiyatlar $description', (tester) async {
          await _prices(tester, await start(tester, Visitor.owner));
        });

        testWidgets('FR-65: askı görünümü $description', (tester) async {
          final app = await start(tester, Visitor.employee);
          app.fakeApi.error('OWNER_SUSPENDED', status: 403);
          await app.go(tester, AppRoutes.myPitches);
          app.fakeApi.error('OWNER_SUSPENDED', status: 403);
          await app.push(tester, AppRoutes.editPitch(9));
        });
      }
    }
  }
}

Future<void> _list(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(200, []);
  await app.go(tester, AppRoutes.myPitches);
  await app.go(tester, AppRoutes.calendar);
  app.fakeApi.reply(200, [
    for (var id = 1; id < 5; id++)
      pitchSummaryJson(id, {'name': _longName, 'status': 'HOURS_MISSING', 'reviewCount': 12345678}),
  ]);
  await app.go(tester, AppRoutes.myPitches);
}

Future<void> _newPitch(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(200, []);
  await tester.tap(find.text('Saha ekle'));
  await tester.pumpAndSettle();
  await _press(tester, 'Sahayı ekle');
  await _withKeyboard(tester, () => _enter(tester, 'Saha adı', _longName));

  await _scrollTo(tester, find.byType(SelectField), const Offset(0, -60));
  await tester.tap(find.byType(SelectField));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(OptionRow, "7'ye 7"));
  await tester.pumpAndSettle();
  app.fakeApi.offline();
  await _press(tester, 'Sahayı ekle');
  expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);

  await app.back(tester);
  app.fakeApi.reply(200, []);
  await tester.submit('Kaydetmeden çık');
  expect(app.location, AppRoutes.myPitches);
}

Future<void> _edit(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(
    200,
    pitchDetailJson({
      'name': _longName,
      'status': 'HOURS_MISSING',
      'hoursMissing': true,
      'pricesMissing': true,
      'reviewCount': 12345678,
      'photoIds': [1, 2, 3, 4],
    }),
  );
  await app.push(tester, AppRoutes.editPitch(9));

  await _scrollTo(tester, find.text('Yayından kaldır'), const Offset(0, -60));
  await tester.tap(find.text('Yayından kaldır'));
  await tester.pumpAndSettle();
  app.fakeApi.reply(409, {
    'status': 409,
    'code': 'PITCH_HAS_BOOKINGS',
    'conflicts': [
      for (final conflict in conflictsJson)
        {...conflict, if (conflict['customerName'] != null) 'customerName': _longName},
    ],
  });
  await tester.submit('Yayından kaldır');
  expect(find.text('Saha yayından kaldırılamadı'), findsOneWidget);
  await app.back(tester);

  PhotoPicker.pick = () async => throw const UnreadablePhoto();
  await _scrollTo(tester, find.text('Ekle'), const Offset(0, -60));
  await tester.tap(find.text('Ekle'));
  await tester.pumpAndSettle();

  tester.widget<PhotoGrid>(find.byType(PhotoGrid)).onTap(1);
  await tester.pumpAndSettle();
  expect(find.text('Kapak fotoğrafı yap'), findsOneWidget);
  await tester.tap(find.text('Fotoğrafı sil'));
  await tester.pumpAndSettle();
  app.fakeApi.offline();
  await tester.submit('Sil');
  await app.back(tester);
}

/// En uzun yazılarla: araya değişmeyen gün giren değişiklik, haftanın en uzun adlı günleri.
Future<void> _hours(WidgetTester tester, TestApp app) async {
  app.fakeApi
    ..when(
      'GET',
      hoursPath,
      200,
      workingHoursJson(
        upcoming: {
          '2027-11-10': weekJson({1: (16, 0), 3: (16, 0), 5: (16, 0), 7: null}),
        },
      ),
    )
    ..reply(200, pitchDetailJson({'name': _longName}));
  await app.push(tester, AppRoutes.editPitch(9, tab: 'hours'));

  await _tap(tester, find.widgetWithText(DayHoursRow, 'Çarşamba'));
  await _tap(tester, find.text('Bütün günlere uygula'));
  await _tap(tester, find.widgetWithText(SelectField, 'Açılış'));
  await _tap(tester, find.widgetWithText(OptionRow, '20:00'));
  await _tap(tester, tester.button('Tamam'));
  expect(find.text('Değişti'), findsWidgets);

  await _scrollTo(tester, find.widgetWithText(SelectField, 'Bugün'), const Offset(0, 60));
  await _tap(tester, find.widgetWithText(SelectField, 'Bugün'));
  expect(find.byType(MonthCalendar), findsOneWidget);
  await app.back(tester);

  app.fakeApi.reply(422, {'status': 422, 'code': 'HOURS_OVERLAP', 'dayOfWeek': 5});
  await _press(tester, 'Kaydet');
  expect(find.textContaining('kapanıyor ama').hitTestable(), findsOneWidget);
  app.fakeApi.reply(409, {'status': 409, 'code': 'PITCH_HAS_BOOKINGS', 'conflicts': conflictsJson});
  await _press(tester, 'Kaydet');
  expect(find.text('Çalışma saatleri değiştirilemedi'), findsOneWidget);
}

Future<void> _prices(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(
    200,
    pitchDetailJson({'name': _longName, 'status': 'PRICES_MISSING', 'pricesMissing': true}),
  );
  await app.push(tester, AppRoutes.editPitch(9, tab: 'prices'));
  await _press(tester, 'Kaydet');
  expect(find.text('Gündüz ve akşam fiyatını yaz.').hitTestable(), findsWidgets);

  await _withKeyboard(tester, () async {
    await tester.enterText(find.byType(EditableText).first, '12345678,50');
    await tester.pumpAndSettle();
  });
  await _scrollTo(tester, find.byType(SelectField), const Offset(0, -60));
  await _tap(tester, find.byType(SelectField));
  expect(find.text('Saat seç'), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// [action] sürerken klavye ekranın yaklaşık yarısını kaplar.
Future<void> _withKeyboard(WidgetTester tester, Future<void> Function() action) async {
  tester.view.viewInsets = FakeViewPadding(bottom: tester.view.physicalSize.height * 0.45);
  await tester.pumpAndSettle();
  await action();
  tester.view.viewInsets = FakeViewPadding.zero;
  await tester.pumpAndSettle();
}

/// Kısa ekranda alan yukarıda, düğme aşağıda kalabilir; önce ona kaydırır.
Future<void> _enter(WidgetTester tester, String label, String text) async {
  await _scrollTo(tester, find.text(label), const Offset(0, 60));
  await tester.enter(label, text);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String label) async {
  await _scrollTo(tester, tester.button(label), const Offset(0, -60));
  await tester.submit(label);
}

Future<void> _scrollTo(WidgetTester tester, Finder finder, Offset step) async {
  await tester.dragUntilVisible(finder, find.byType(CustomScrollView).last, step);
  await tester.pumpAndSettle();
}
