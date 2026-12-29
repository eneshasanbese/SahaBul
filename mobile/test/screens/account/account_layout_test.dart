import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/app_row.dart';

import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';
import '../../support/test_clock.dart';

/// Dört ekranı, adımlarını ve üç form penceresini hatalı alanlarıyla açar.
/// Taşma, Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema '
          'taşma vermez',
          (tester) async {
            setScreen(tester, size, textScale: textScale);
            setSystemBars(tester, top: 24, bottom: 16);
            useTestClock(tester);
            final app = TestApp(screens: screenBuilders);
            await app.theme.select(theme);
            await app.pump(tester);

            await _login(tester, app);
            await _passwordReset(tester, app);
            await _register(tester, app);
            await _account(tester, app);
          },
        );
      }
    }
  }
}

Future<void> _login(WidgetTester tester, TestApp app) async {
  await _enter(tester, 'E-posta', 'player@example.com');
  await _enter(tester, 'Parola', 'parola12');
  app.fakeApi.error('ACCOUNT_PASSIVE');
  await _press(tester, 'Giriş yap');
  expect(find.textContaining('Hesabın kapalı.'), findsOneWidget);
}

Future<void> _passwordReset(WidgetTester tester, TestApp app) async {
  await app.push(tester, AppRoutes.passwordReset);
  await _press(tester, 'Kod gönder');
  await _enter(tester, 'E-posta', 'player@example.com');
  app.fakeApi.reply(204);
  await _press(tester, 'Kod gönder');
  await _press(tester, 'Kodu doğrula');
  await tester.enterCode('012345');
  app.fakeApi.reply(204);
  await _press(tester, 'Kodu doğrula');
  await _press(tester, 'Parolayı değiştir');
  expect(find.text('3/3'), findsOneWidget);
  await app.go(tester, AppRoutes.login);
}

Future<void> _register(WidgetTester tester, TestApp app) async {
  await app.push(tester, AppRoutes.register);
  await tester.tap(find.text('İşletme sahibi'));
  await tester.pumpAndSettle();
  await _press(tester, 'Devam et');
  await _enter(tester, 'Ad soyad', 'Örnek Sahip');
  await _enter(tester, 'E-posta', 'cok-uzun-bir-e-posta-adresi-olan-isletme-sahibi@example.com');
  await _enter(tester, 'Telefon', '5550000001');
  await _enter(tester, 'Parola', 'parola12');
  app.fakeApi.reply(200, {'resendAfterSeconds': 60});
  await _press(tester, 'Devam et');
  await _press(tester, 'Doğrula');
  expect(find.text('2/2'), findsOneWidget);
}

Future<void> _account(WidgetTester tester, TestApp app) async {
  await app.logIn(tester, Visitor.owner);
  app.fakeApi.reply(200, {
    ...accountJson(Visitor.owner),
    'fullName': 'Abdurrahmangazi Karahisarlıoğulları',
    'email': 'cok-uzun-bir-e-posta-adresi-olan-isletme-sahibi@example.com',
  });
  await app.go(tester, AppRoutes.account);

  for (final (row, button) in [
    ('Adı değiştir', 'Kaydet'),
    ('Telefonu değiştir', 'Kaydet'),
    ('Parolayı değiştir', 'Parolayı değiştir'),
  ]) {
    await _tapRow(tester, row);
    app.fakeApi.offline();
    if (row == 'Parolayı değiştir') {
      await tester.enter('Mevcut parola', 'parola12');
      await tester.enter('Yeni parola', 'yeniparola1');
    }
    await _press(tester, button);
    expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
    await app.back(tester);
  }
  await _tapRow(tester, 'Tema');
  await app.back(tester);
}

/// Kısa ekranda alan yukarıda, düğme aşağıda kalabilir; önce ona kaydırır.
Future<void> _enter(WidgetTester tester, String label, String text) async {
  await _scrollTo(tester, find.text(label), const Offset(0, 60));
  await tester.enter(label, text);
}

Future<void> _press(WidgetTester tester, String label) async {
  await _scrollTo(tester, tester.button(label), const Offset(0, -60));
  await tester.submit(label);
}

Future<void> _tapRow(WidgetTester tester, String text) async {
  final row = find.widgetWithText(AppRow, text);
  await _scrollTo(tester, row, const Offset(0, -60));
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder, Offset step) async {
  await tester.dragUntilVisible(finder, find.byType(CustomScrollView).last, step);
  await tester.pumpAndSettle();
}
