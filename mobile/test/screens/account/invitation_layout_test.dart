import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/form_tester.dart';
import '../../support/invitation_screen.dart';
import '../../support/screen.dart';

final _email = '${'uzun-e-posta-adresi-'.padRight(63, 'x')}@example.com';
final _business = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');

/// Daveti kabul et'in bütün görünümlerini klavye açıkken de çizer. Taşma, Flutter'ın
/// hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema '
          'taşma vermez',
          (tester) async {
            final app = await startInvitation(tester);
            setScreen(tester, size, textScale: textScale);
            setSystemBars(tester, top: 24, bottom: 16);
            await app.theme.select(theme);
            await tester.pumpAndSettle();

            await app.push(tester, AppRoutes.invitation);
            await _press(tester, 'Devam et');
            await _withKeyboard(tester);
            await _scrollTo(tester, tester.fieldOf('E-posta'));
            await tester.enter('E-posta', _email);
            await tester.enterCode(invitationCode);
            app.fakeApi.reply(200, {'nextStep': 'REGISTER'});
            await _press(tester, 'Devam et');
            await _press(tester, joinButton);
            await _withKeyboard(tester);
            await _scrollTo(tester, tester.fieldOf('Telefon'));
            await tester.enter('Telefon', '5550000001');
            await _scrollTo(tester, tester.fieldOf('Parola'));
            await tester.enter('Parola', 'parola12');
            app.fakeApi.error('INVITATION_UNAVAILABLE');
            await _press(tester, joinButton);
            expect(find.byType(StatusView), findsOneWidget);

            await app.logIn(tester, Visitor.player);
            await app.push(tester, AppRoutes.invitation);
            await _press(tester, joinButton);
            await _withKeyboard(tester);
            await _scrollTo(tester, find.text('Davet kodu'));
            await tester.enterCode(invitationCode);
            app.fakeApi.reply(
              409,
              blockedJson([
                for (final type in ['HOLD', 'BOOKING', 'AD', 'JOIN_REQUEST', 'PARTICIPATION'])
                  blockerJson(type, business: _business, pitch: _business),
              ]),
            );
            await _press(tester, joinButton);
            expect(tester.records, hasLength(5));
            await _press(tester, 'Tamam');
          },
        );
      }
    }
  }
}

Future<void> _withKeyboard(WidgetTester tester) async {
  tester.view.viewInsets = const FakeViewPadding(bottom: 200);
  await tester.pumpAndSettle();
  tester.view.viewInsets = FakeViewPadding.zero;
  await tester.pumpAndSettle();
}

/// Kısa ekranda düğme aşağıda, alan yukarıda kalabilir; önce ona kaydırır.
Future<void> _press(WidgetTester tester, String label) async {
  await _scrollTo(tester, tester.button(label), const Offset(0, -60));
  await tester.submit(label);
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder finder, [
  Offset step = const Offset(0, 60),
]) async {
  await tester.dragUntilVisible(finder, find.byType(CustomScrollView).last, step);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
