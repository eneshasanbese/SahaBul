import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/join_request_card.dart';
import 'package:sahabul/widgets/cards/player_ad_card.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/paged_list.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');
final _long = {'businessName': _longName, 'pitchName': _longName, 'districtName': _longName};
final _longAd = adCardJson(1, {
  ..._long,
  'pendingRequestCount': 12345678,
  'positions': [
    for (final open in [0, 10])
      adPositionJson({
        'position': 'MIDFIELDER',
        'level': 'BEGINNER',
        'openCount': open,
        'feePerPerson': 99999999.5,
      }),
  ],
});

/// İki ekranı ve pencerelerini uzun yazılarla açar. Taşma, Flutter'ın hatası olarak
/// testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final name = '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema';

        Future<TestApp> start(WidgetTester tester) async {
          final app = await startAds(tester);
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          await app.theme.select(theme);
          await tester.pumpAndSettle();
          return app;
        }

        testWidgets('FR-65: İlanlar $name taşma vermez', (tester) async {
          final app = await start(tester);
          app.fakeApi.reply(200, pageJson([_longAd], totalItems: 12345678));
          await app.go(tester, AppRoutes.ads);
          expect(find.byType(PlayerAdCard), findsOneWidget);
          await _filter(tester, app);
          await _otherTabs(tester, app);
        });

        testWidgets('FR-65: İlan aç $name taşma vermez, yazılan alan klavyenin üstündedir', (
          tester,
        ) async {
          final app = await start(tester);
          app.fakeApi.reply(200, playerBookingJson({..._long, 'provinceName': _longName}));
          await app.push(tester, AppRoutes.booking(40));
          await tester.tapRow(openAdRow);
          await _newAd(tester, app, size);
        });
      }
    }
  }
}

/// Dört filtreyi uygular; dolu ve boş listede kartlara yer kalır.
Future<void> _filter(WidgetTester tester, TestApp app) async {
  await tester.openFilter();
  await tester.select('İl', 'İstanbul');
  await tester.select('İlçe', 'Kâğıthane');
  await tester.select('Tarih', 'Cmt 26 Aralık');
  await tester.select('Mevki', 'Orta saha');
  await tester.select('Seviye', 'Başlangıç');
  app.fakeApi.reply(200, pageJson([_longAd, _longAd], totalItems: 12345678));
  await tester.submit(showAds);
  expect(find.byType(SheetFrame), findsNothing);
  expect(tester.chips, hasLength(4));
  final list = find.byWidgetPredicate((widget) => widget is PagedList);
  expect(tester.getSize(list).height, greaterThanOrEqualTo(120));

  app.fakeApi.reply(200, pageJson([]));
  await tester.ensureVisible(find.text('Başlangıç').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Orta saha').first);
  await tester.pumpAndSettle();
  expect(tester.getSize(find.byType(StatusView)).height, greaterThanOrEqualTo(120));
}

Future<void> _otherTabs(WidgetTester tester, TestApp app) async {
  Future<void> openTab(String label, List<Map<String, dynamic>> items) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    app.fakeApi.reply(200, pageJson(items));
    await tester.selectTab(label);
  }

  await openTab('İlanlarım', [
    {..._longAd, 'status': 'CLOSED'},
  ]);
  expect(find.byType(PlayerAdCard), findsOneWidget);
  await openTab('İsteklerim', [
    joinRequestJson(1, {
      ..._long,
      'status': 'ACCEPTED',
      'matchCancelled': true,
      'position': 'MIDFIELDER',
      'level': 'BEGINNER',
    }),
  ]);
  expect(find.byType(JoinRequestCard), findsOneWidget);
}

/// Beş hatalı satır, klavye açıkken yazma ve çıkış onayı.
Future<void> _newAd(WidgetTester tester, TestApp app, Size size) async {
  for (var i = 0; i < 4; i++) {
    await tester.addRow();
  }
  await tester.publish();
  expect(tester.pairError(1), isNotNull);
  expect(app.fakeApi.sent.where((request) => request.startsWith('POST')), isEmpty);

  await tester.fillRow(5, position: 'Fark etmez', count: '10');
  final keyboard = size.height * 0.45;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  final fee = tester.rowField(5, 'Kişi başı ücret');
  await tester.showKeyboard(fee);
  await tester.enterText(fee, '99999999,50');
  await tester.pumpAndSettle();
  expect(tester.getRect(fee).bottom, lessThanOrEqualTo(size.height - keyboard));

  final note = find.descendant(
    of: tester.fieldOf('Not (isteğe bağlı)'),
    matching: find.byType(EditableText),
  );
  await tester.showKeyboard(note);
  await tester.enterText(note, 'Uzun not. '.padRight(500, 'ş'));
  await tester.pumpAndSettle();
  expect(tester.getRect(note).bottom, lessThanOrEqualTo(size.height - keyboard));

  await app.back(tester);
  expect(find.text('Kaydetmeden çıkılsın mı?'), findsOneWidget);
  tester.view.resetViewInsets();
  await tester.pumpAndSettle();
}
