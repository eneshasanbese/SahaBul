import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/business/business_card.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Halı Saha ve Spor Tesisleri İşletmesi '.padRight(150, 'ğ');
final _longAddress = 'Örnek Mahallesi, Uzun Cadde No: 1 '.padRight(500, 'ş');
const _path = '/api/admin/businesses';

/// İki ekranı ve bütün pencerelerini uzun adla, klavye kapalı ve açıkken açar.
/// Taşma, Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final description =
            '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema taşma vermez';

        Future<TestApp> start(WidgetTester tester) async {
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          Countdown.now = () => DateTime.utc(2026, 12, 26, 9);
          addTearDown(() => Countdown.now = DateTime.now);
          final app = TestApp(screens: screenBuilders);
          app.fakeApi.when('GET', '/api/provinces', 200, provincesJson);
          await app.theme.select(theme);
          await app.pump(tester);
          return app;
        }

        testWidgets('FR-65: İşletmem $description', (tester) async {
          final app = await start(tester);
          await _application(tester, app);
          await _approvedBusiness(tester, app);
        });

        testWidgets('FR-65: İşletmeler $description', (tester) async {
          final app = await start(tester);
          await _lists(tester, app);
          await _sheets(tester, app);
        });
      }
    }
  }
}

Map<String, dynamic> _business(String status) =>
    businessJson(status, {'name': _longName, 'address': _longAddress});

Future<void> _application(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(204);
  await app.logIn(tester, Visitor.pendingOwner);
  await _press(tester, 'Başvuruyu gönder');
  await _withKeyboard(tester, () => _enter(tester, 'Açık adres', _longAddress));

  app.fakeApi.reply(200, _business('REJECTED'));
  await app.go(tester, AppRoutes.notifications);
  await app.go(tester, AppRoutes.business);
  await _scrollTo(tester, find.widgetWithText(SelectField, 'İl'), const Offset(0, -60));
  await tester.tap(find.widgetWithText(SelectField, 'İl'));
  await tester.pumpAndSettle();
  await _withKeyboard(tester, () => tester.enterText(find.byType(EditableText).last, 'ada'));
  await tester.tap(find.widgetWithText(OptionRow, 'Adana'));
  await tester.pumpAndSettle();

  app.fakeApi.reply(200, _business('PENDING'));
  await app.go(tester, AppRoutes.notifications);
  await app.go(tester, AppRoutes.business);
  expect(find.text('İnceleniyor'), findsOneWidget);
}

Future<void> _approvedBusiness(WidgetTester tester, TestApp app) async {
  await app.logIn(tester, Visitor.owner);
  // Dolu adres alanı kaydırmayı kendi yazısına alır; burada kısa adres yeter.
  app.fakeApi.reply(200, businessJson('APPROVED', {'name': _longName}));
  await app.push(tester, AppRoutes.accountBusiness);
  await _enter(tester, 'İşletme adı', 'Yeni ad');
  app.fakeApi.offline();
  await _press(tester, 'Kaydet');
  expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
  await app.back(tester);
  await tester.submit('Kaydetmeden çık');
  expect(app.location, AppRoutes.calendar);
}

Map<String, dynamic> _summary(int id, [Map<String, dynamic> changes = const {}]) =>
    businessSummaryJson(id, {'name': _longName, 'ownerName': _longName, ...changes});

Future<void> _lists(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(200, pageJson([_summary(1), _summary(2)]));
  await app.logIn(tester, Visitor.admin);

  app.fakeApi.reply(
    200,
    pageJson([
      _summary(3, {'ownerSuspended': true}),
    ]),
  );
  await _selectTab(tester, 'Onaylı');
  await _withKeyboard(tester, () async {
    app.fakeApi.reply(200, pageJson([_summary(3)], totalItems: 12345678));
    await tester.enterText(find.byType(EditableText), 'çok');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('12.345.678 işletme bulundu'), findsOneWidget);

    app.fakeApi.reply(200, pageJson([]));
    await tester.enterText(find.byType(EditableText), 'yok');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('İşletme bulunamadı', skipOffstage: false), findsOneWidget);
  });

  app.fakeApi.reply(
    200,
    pageJson([
      _summary(5, {'decidedAt': '2025-12-23T09:00:00Z'}),
    ]),
  );
  await _selectTab(tester, 'Reddedilen');
}

Future<void> _sheets(WidgetTester tester, TestApp app) async {
  Future<void> open(String status) async {
    app.fakeApi.when(
      'GET',
      '$_path/1',
      200,
      businessDetailJson(1, status, {
        'name': _longName,
        'ownerName': _longName,
        'address': _longAddress,
        if (status == 'REJECTED') 'rejectionReason': _longAddress,
        'pitches': [
          {'id': 1, 'name': _longName, 'status': 'HOURS_MISSING'},
        ],
      }),
    );
    app.fakeApi.reply(200, pageJson([_summary(1)]));
    await _selectTab(tester, 'Bekleyen');
    await tester.tap(find.byType(BusinessCard).first);
    await tester.pumpAndSettle();
  }

  for (final status in ['REJECTED', 'APPROVED']) {
    await open(status);
    app.fakeApi.reply(200, pageJson([_summary(1)]));
    await app.back(tester);
  }

  await open('PENDING');
  await tester.tap(find.text('Onayla'));
  await tester.pumpAndSettle();
  app.fakeApi.offline();
  await tester.submit('Onayla');
  expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
  await app.back(tester);

  await open('PENDING');
  await tester.tap(find.text('Reddet'));
  await tester.pumpAndSettle();
  await _withKeyboard(tester, () async {
    await tester.submit('Reddet');
    expect(find.text('Gerekçeyi yaz.', skipOffstage: false), findsOneWidget);
    await tester.enter('Gerekçe', _longAddress);
    await tester.pumpAndSettle();
  });
  app.fakeApi
    ..reply(204)
    ..reply(200, pageJson([]));
  await tester.submit('Reddet');
  expect(stripText('$_longName reddedildi.'), findsOneWidget);
}

/// [action] sürerken klavye ekranın yaklaşık yarısını kaplar.
Future<void> _withKeyboard(WidgetTester tester, Future<void> Function() action) async {
  tester.view.viewInsets = FakeViewPadding(bottom: tester.view.physicalSize.height * 0.45);
  await tester.pumpAndSettle();
  await action();
  await tester.pumpAndSettle();
  tester.view.viewInsets = FakeViewPadding.zero;
  await tester.pumpAndSettle();
}

Future<void> _selectTab(WidgetTester tester, String label) async {
  final tab = find.descendant(of: find.byType(AppTabs), matching: find.text(label));
  await tester.ensureVisible(tab);
  await tester.tap(tab);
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
