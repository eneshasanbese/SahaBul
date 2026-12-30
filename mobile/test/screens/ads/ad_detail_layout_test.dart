import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/buttons/icon_tap.dart';
import 'package:sahabul/widgets/cards/wanted_players_card.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');
final _longPerson = 'Çok Uzun Adlı Oyuncu '.padRight(100, 'ş');
final _long = {
  'businessName': _longName,
  'pitchName': _longName,
  'districtName': _longName,
  'provinceName': _longName,
  'ownerName': _longPerson,
  'note': 'Uzun not. '.padRight(500, 'ş'),
  'positions': [
    for (var id = 21; id < 26; id++)
      adPositionJson({
        'id': id,
        'position': id == 25 ? 'ANY' : 'MIDFIELDER',
        'level': 'BEGINNER',
        'neededCount': 10,
        'openCount': id == 22 ? 0 : 10,
        'feePerPerson': 99999999.5,
      }),
  ],
};

/// Ekranı ve pencerelerini uzun yazılarla açar. Taşma, Flutter'ın hatası olarak
/// testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final name = '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema';

        Future<TestApp> start(WidgetTester tester, Map<String, dynamic> ad) async {
          final app = await startAd(tester);
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          await app.theme.select(theme);
          await tester.pumpAndSettle();
          app.fakeApi.reply(200, ad);
          await app.push(tester, AppRoutes.ad(9));
          return app;
        }

        testWidgets('FR-65: katılmak isteyende $name taşma vermez', (tester) async {
          final app = await start(tester, adDetailJson({..._long, 'lastHour': true}));
          await _select(tester, size);

          app.fakeApi.error('POSITION_FULL', status: 409);
          app.fakeApi.offline();
          await tester.submit('İstek gönder');
          expect(find.textContaining('Bu yer az önce doldu.'), findsOneWidget);

          app.fakeApi.reply(200, requestedAdJson('ACCEPTED', ad: _long));
          await leaveAndReturn(tester, app);
          await tester.tapRow('Katılımdan vazgeç');
          expect(find.byType(SheetFrame), findsOneWidget);
          app.fakeApi.error('LAST_HOUR');
          await tester.submit('Katılımdan vazgeç');
        });

        testWidgets('FR-65: ilan sahibinde $name taşma vermez', (tester) async {
          final app = await start(
            tester,
            ownAdJson({
              ..._long,
              'requests': [
                adRequestJson(7, name: _longPerson),
                adRequestJson(8, positionId: 22, name: _longPerson),
              ],
              'participants': [adParticipantJson(5, name: _longPerson)],
              'totalRequestCount': 3,
            }),
          );
          final remove = find.byWidgetPredicate(
            (widget) => widget is IconTap && widget.label.endsWith('çıkar'),
          );
          await tester.ensureVisible(remove);
          await tester.pumpAndSettle();
          await tester.tap(remove);
          await tester.pumpAndSettle();
          expect(find.byType(SheetFrame), findsOneWidget);
          app.fakeApi.error('LAST_HOUR');
          await tester.submit('Çıkar');
          app.fakeApi.offline();
          await app.back(tester);
          await tester.tapRow('İlanı kapat');
          expect(find.byType(SheetFrame), findsOneWidget);
        });
      }
    }
  }
}

/// Son satırı seçer; çubuk açıkken bütün satırlar çubuğun üstüne kaydırılabilir.
Future<void> _select(WidgetTester tester, Size size) async {
  await tester.tapPosition('Fark etmez');
  await tester.pumpAndSettle();
  expect(tester.selectedRow, 'Fark etmez · Başlangıç');
  final bar = tester.getRect(find.byType(SelectionBar));
  expect(bar.height, lessThan(size.height / 2));

  await tester.drag(find.byType(CustomScrollView), const Offset(0, -20000));
  await tester.pumpAndSettle();
  final scroll = tester.getRect(find.byType(CustomScrollView));
  expect(scroll.bottom, lessThanOrEqualTo(bar.top));
  expect(tester.getRect(find.byType(WantedPlayersCard)).bottom, lessThan(bar.top));
}
