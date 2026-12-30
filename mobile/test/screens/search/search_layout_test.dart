import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/pitch_card.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/paged_list.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_card_json.dart';
import '../../support/screen.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');

final _longCard = {
  'businessName': _longName,
  'name': _longName,
  'districtName': _longName,
  'reviewCount': 12345678,
  'lowestPrice': 12345678.5,
  'highestPrice': 99999999.5,
};

/// Saha arama'yı ve pencerelerini uzun adla, dört etiketle, klavye kapalı ve açıkken
/// açar. Taşma, Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: Saha arama ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} '
          'tema taşma vermez',
          (tester) async {
            setScreen(tester, size, textScale: textScale);
            setSystemBars(tester, top: 24, bottom: 16);
            final app = searchApp();
            await app.theme.select(theme);
            await app.pump(tester);
            app.fakeApi.reply(200, pageJson([pitchCardJson(1, _longCard)]));
            await showSearchScreen(tester, app, Visitor.player);

            await _filter(tester, app);
            await _keyboard(tester, app, size);
            await _favorites(tester, app);
          },
        );
      }
    }
  }
}

/// Hatalı alanları gösterir, sonra dört filtreyi uygular.
Future<void> _filter(WidgetTester tester, TestApp app) async {
  await tester.openFilter();
  await tester.select('İl', 'İstanbul');
  await tester.select('Tarih', 'Cmt 26 Aralık');
  await tester.enter('En az fiyat', '123456789');
  await tester.submit(showPitches);
  expect(find.byType(SheetFrame), findsOneWidget);

  await tester.select('İlçe', 'Kadıköy');
  await tester.select('Saat', '21:00');
  await tester.enter('En az fiyat', '12345678,50');
  await tester.enter('En çok fiyat', '99999999,50');
  await tester.ensureVisible(find.text('4 ve üstü'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('4 ve üstü'));
  app.fakeApi.reply(
    200,
    pageJson([
      for (var id = 1; id < 4; id++) pitchCardJson(id, {..._longCard, 'slotPrice': 12345678.5}),
    ], totalItems: 12345678),
  );
  await tester.submit(showPitches);
  expect(tester.chips, hasLength(4));
  expect(find.byType(PitchCard), findsWidgets);
}

/// Klavye açıkken liste, hata ve boş durum en az 120 yüksekliktedir; arama alanı görünür.
Future<void> _keyboard(WidgetTester tester, TestApp app, Size size) async {
  final keyboard = size.height * 0.45;
  tester.view
    ..viewInsets = FakeViewPadding(bottom: keyboard)
    ..padding = const FakeViewPadding(top: 24);
  await tester.showKeyboard(tester.searchInput);
  await tester.pumpAndSettle();
  expect(tester.getSize(find.byWidgetPredicate((widget) => widget is PagedList)).height, atLeast);
  final input = tester.getRect(tester.searchInput);
  expect(input.top, greaterThanOrEqualTo(0));
  expect(input.bottom, lessThanOrEqualTo(size.height - keyboard));

  app.fakeApi.offline();
  await tester.type('mer');
  await tester.pumpAndSettle();
  expect(tester.getRect(tester.searchInput).bottom, lessThanOrEqualTo(size.height - keyboard));
  app.fakeApi.reply(200, pageJson([]));
  await tester.type('merk');
  await tester.pumpAndSettle();
  expect(tester.getSize(find.byType(StatusView)).height, atLeast);

  tester.view
    ..viewInsets = FakeViewPadding.zero
    ..padding = const FakeViewPadding(top: 24, bottom: 16);
  await tester.pumpAndSettle();
}

final atLeast = greaterThanOrEqualTo(120);

Future<void> _favorites(WidgetTester tester, TestApp app) async {
  app.fakeApi.reply(
    200,
    pageJson([
      pitchCardJson(1, _longCard),
      {...hiddenPitchCardJson(2), 'businessName': _longName},
    ]),
  );
  await tester.ensureVisible(find.text('Favorilerim'));
  await tester.pumpAndSettle();
  await tester.selectTab('Favorilerim');
  expect(find.byType(PitchCard), findsWidgets);
}
