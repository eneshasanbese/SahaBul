import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');
final _longReason = 'Zemin bakımı uzadı, saha kullanılamıyor. '.padRight(500, 'ş');

final _long = {
  'businessName': _longName,
  'pitchName': _longName,
  'districtName': _longName,
  'provinceName': _longName,
  'address': _longName,
  'price': 99999999.5,
};
final _customer = {'fullName': _longName, 'phone': '+905550000009', 'enteredByName': _longName};

/// İki ekranı ve iptal penceresini uzun yazılarla açar. Taşma, Flutter'ın hatası
/// olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final name = '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema';

        Future<TestApp> start(WidgetTester tester, Visitor visitor) async {
          final app = await startBookings(tester, visitor: visitor);
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          await app.theme.select(theme);
          await tester.pumpAndSettle();
          return app;
        }

        testWidgets('FR-65: oyuncuda $name taşma vermez', (tester) async {
          final app = await start(tester, Visitor.player);
          app.fakeApi.reply(200, pageJson([]));
          await app.go(tester, AppRoutes.bookings);
          expect(find.byType(StatusView), findsOneWidget);
          app.fakeApi.reply(
            200,
            pageJson([
              bookingCardJson(1, {..._long, 'cancelledByRole': 'ADMIN'}),
            ]),
          );
          await tester.tap(find.text('İptal edilmiş'));
          await tester.pumpAndSettle();
          expect(find.byType(BookingCard), findsOneWidget);

          app.fakeApi.reply(200, playerBookingJson(_long));
          await app.push(tester, AppRoutes.booking(40));
          await tester.tapRow(cancelRow);
          app.fakeApi.error('CANCEL_WINDOW_CLOSED');
          await tester.submit(cancelButton);
          app.fakeApi.reply(200, {...cancelledBookingJson(reason: _longReason), ..._long});
          await app.back(tester);
          expect(tester.info.first.last.$2, _longReason);
          await tester.ensureVisible(find.text('Saha sayfası'));
        });

        testWidgets('FR-65: işletmede $name taşma vermez', (tester) async {
          final app = await start(tester, Visitor.owner);
          app.fakeApi.reply(200, phoneBookingJson({..._long, 'customer': _customer}));
          await app.push(tester, AppRoutes.booking(40));
          await tester.tapRow(cancelRow);

          final keyboard = size.height * 0.45;
          tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
          await tester.showKeyboard(find.byType(EditableText));
          await tester.pumpAndSettle();
          await tester.submit(cancelButton);
          await tester.enter('Gerekçe', _longReason);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(tester.button(cancelButton)).bottom,
            lessThanOrEqualTo(size.height - keyboard),
          );
          app.fakeApi.error('MATCH_STARTED');
          await tester.submit(cancelButton);
          expect(find.text('Maç başladığı için iptal edilemez.'), findsOneWidget);
          app.fakeApi.reply(
            200,
            phoneBookingJson({
              ..._long,
              'customer': _customer,
              'status': 'CANCELLED',
              'cancellable': false,
              'cancellation': cancellationJson(role: 'OWNER', name: _longName, reason: _longReason),
            }),
          );
          await tester.submit(cancelButton);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(find.byType(SheetFrame), findsNothing);
          expect(app.fakeApi.requests.last.body, {'reason': _longReason});
          expect(tester.info.last.last.$2, _longReason);
        });
      }
    }
  }
}
