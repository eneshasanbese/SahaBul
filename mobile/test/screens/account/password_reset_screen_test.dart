import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/screens/account/login_screen.dart';
import 'package:sahabul/widgets/fields/code_field.dart';

import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';
import '../../support/test_clock.dart';

const _codeSent = 'Bu e-postayla doğrulanmış bir hesap varsa kod gönderildi.';
const _invalidCode = 'Kod yanlış veya süresi dolmuş.';
const _pitch = '/pitches/5';

void main() {
  late TestApp app;

  Future<void> open(WidgetTester tester) async {
    setScreen(tester, const Size(360, 740));
    useTestClock(tester);
    app = TestApp(screens: screenBuilders);
    await app.pump(tester);
    await app.push(tester, AppRoutes.loginThen(_pitch));
    await tester.tap(find.text('Parolamı unuttum'));
    await tester.pumpAndSettle();
  }

  Future<void> openCodeStep(WidgetTester tester) async {
    await tester.enter('E-posta', ' player@example.com ');
    app.fakeApi.reply(204);
    await tester.submit('Kod gönder');
  }

  Future<void> openPasswordStep(WidgetTester tester) async {
    await openCodeStep(tester);
    await tester.enterCode('012345');
    app.fakeApi.reply(204);
    await tester.submit('Kodu doğrula');
  }

  testWidgets('FR-05: üç adım; bitince Giriş ve bilgi şeridi, returnTo korunur', (tester) async {
    await open(tester);
    expect(find.text('Parolanı sıfırla'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);

    await openCodeStep(tester);
    expect(find.text('Kodu gir'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.textRange.ofSubstring(_codeSent), findsOne);

    await tester.enterCode('012345');
    app.fakeApi.reply(204);
    await tester.submit('Kodu doğrula');
    expect(find.text('Yeni parola belirle'), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);

    await tester.enter('Yeni parola', 'yeniparola1');
    app.fakeApi.reply(204);
    await tester.submit('Parolayı değiştir');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(stripText('Parolan değişti. Yeni parolanla giriş yap.'), findsOneWidget);

    final [request, verification, confirmation] = app.fakeApi.requests;
    expect('$request', 'POST /api/auth/password-reset');
    expect(request.body, {'email': 'player@example.com'});
    expect('$verification', 'POST /api/auth/password-reset/verify');
    expect(verification.body, {'email': 'player@example.com', 'code': '012345'});
    expect('$confirmation', 'POST /api/auth/password-reset/confirm');
    expect(confirmation.body, {
      'email': 'player@example.com',
      'code': '012345',
      'password': 'yeniparola1',
    });

    await tester.enter('E-posta', 'player@example.com');
    await tester.enter('Parola', 'yeniparola1');
    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.submit('Giriş yap');
    expect(app.location, _pitch);
  });

  testWidgets('FR-05: vazgeçilince Giriş şeritsiz görünür', (tester) async {
    await open(tester);
    await app.back(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('her adım kendi alanını istek göndermeden kontrol eder', (tester) async {
    await open(tester);
    await tester.enter('E-posta', 'a@b');
    await tester.submit('Kod gönder');
    expect(tester.errorOf('E-posta'), 'Geçerli bir e-posta yaz.');
    expect(app.fakeApi.requests, isEmpty);

    await openCodeStep(tester);
    await tester.enterCode('123');
    await tester.submit('Kodu doğrula');
    expect(tester.codeError, '6 haneli kodu yaz.');
    expect(app.fakeApi.requests, hasLength(1));

    await tester.enterCode('012345');
    app.fakeApi.reply(204);
    await tester.submit('Kodu doğrula');
    await tester.enter('Yeni parola', 'parola');
    await tester.submit('Parolayı değiştir');
    expect(
      tester.errorOf('Yeni parola'),
      'Parola en az 8 karakter olmalı; bir harf ve bir rakam içermeli.',
    );
    expect(app.fakeApi.requests, hasLength(2));
  });

  testWidgets('yanlış kodda 2. adımda kalınır', (tester) async {
    await open(tester);
    await openCodeStep(tester);
    await tester.enterCode('999999');
    app.fakeApi.error('INVALID_CODE');
    await tester.submit('Kodu doğrula');

    expect(find.text('2/3'), findsOneWidget);
    expect(tester.codeError, _invalidCode);
  });

  testWidgets('3. adımda geçersizleşen kod 2. adımı hatayla açar', (tester) async {
    await open(tester);
    await openPasswordStep(tester);
    await tester.enter('Yeni parola', 'yeniparola1');
    app.fakeApi.error('INVALID_CODE');
    await tester.submit('Parolayı değiştir');

    expect(find.text('2/3'), findsOneWidget);
    expect(tester.codeError, _invalidCode);
  });

  testWidgets('FR-05: yeni kod 60 saniye sonra aynı e-postaya istenir', (tester) async {
    await open(tester);
    await openCodeStep(tester);
    await tester.enterCode('123');
    expect(find.textContaining('Yeni kod iste ('), findsOneWidget);
    await tester.pump(const Duration(seconds: 55));
    expect(find.textContaining('Yeni kod iste ('), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    app.fakeApi.reply(204);
    await tester.tap(find.text('Yeni kod iste'));
    await tester.pumpAndSettle();
    expect('${app.fakeApi.requests.last}', 'POST /api/auth/password-reset');
    expect(app.fakeApi.requests.last.body, {'email': 'player@example.com'});
    expect(tester.code, isEmpty);
    expect(find.textContaining('Yeni kod iste ('), findsOneWidget);
  });

  testWidgets('kod doğrulanırken "Yeni kod iste" etkisizdir, yazılan kod kalır', (tester) async {
    await open(tester);
    await openCodeStep(tester);
    await tester.pump(const Duration(seconds: 60));
    await tester.enterCode('012345');
    final verification = app.fakeApi.hold();
    await tester.submit('Kodu doğrula', settle: false);

    await tester.tap(find.text('Yeni kod iste'));
    await tester.pump(const Duration(milliseconds: 10));
    expect(tester.code, '012345');

    verification.error('INVALID_CODE');
    await tester.pumpAndSettle();
    expect(app.fakeApi.requests, hasLength(2));
  });

  testWidgets('geri tuşu adım adım döner, bilgiler kalır', (tester) async {
    await open(tester);
    await openPasswordStep(tester);
    await app.back(tester);
    expect(find.byType(CodeField), findsOneWidget);
    expect(tester.code, '012345');
    await app.back(tester);
    expect(tester.textOf('E-posta'), ' player@example.com ');
    await app.back(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('parola değişirken geri tuşu etkisizdir; bağlantı hatası şeritte', (tester) async {
    await open(tester);
    await openPasswordStep(tester);
    await tester.enter('Yeni parola', 'yeniparola1');
    final confirmation = app.fakeApi.hold();
    await tester.submit('Parolayı değiştir', settle: false);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('3/3'), findsOneWidget);

    confirmation.offline();
    await tester.pumpAndSettle();
    expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
    expect(tester.textOf('Yeni parola'), 'yeniparola1');

    app.fakeApi.reply(204);
    await tester.tap(stripText('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(stripText('Parolan değişti. Yeni parolanla giriş yap.'), findsOneWidget);
  });
}
