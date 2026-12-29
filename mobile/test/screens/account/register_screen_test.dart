import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/screens/account/login_screen.dart';
import 'package:sahabul/screens/account/register_screen.dart';
import 'package:sahabul/widgets/fields/code_field.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';

import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';
import '../../support/test_clock.dart';

const _emailTaken = 'Bu e-posta kayıtlı.';
const _phoneTaken = 'Bu telefon kayıtlı.';
const _ownerInfo = 'İşletme bilgilerini kayıttan sonra başvuru formunda yazarsın.';
const _details = {
  'role': 'PLAYER',
  'fullName': 'Örnek Oyuncu',
  'email': 'player@example.com',
  'phone': '+905550000001',
  'password': 'parola12',
};

void main() {
  late TestApp app;

  Future<void> open(WidgetTester tester, {String? returnTo}) async {
    setScreen(tester, const Size(360, 740));
    useTestClock(tester);
    app = TestApp(screens: screenBuilders);
    await app.pump(tester);
    await app.push(tester, AppRoutes.registerThen(returnTo));
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enter('Ad soyad', '  Örnek Oyuncu ');
    await tester.enter('E-posta', ' player@example.com');
    await tester.enter('Telefon', '5550000001');
    await tester.enter('Parola', 'parola12');
  }

  /// 2. adımı açar.
  Future<void> register(WidgetTester tester, {int resendAfterSeconds = 60}) async {
    await fill(tester);
    app.fakeApi.reply(200, {'resendAfterSeconds': resendAfterSeconds});
    await tester.submit('Devam et');
    expect(find.text('E-postanı doğrula'), findsOneWidget);
  }

  void expectFilledFirstStep(WidgetTester tester) {
    expect(find.text('Kayıt ol'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(tester.textOf('Ad soyad'), '  Örnek Oyuncu ');
    expect(tester.textOf('E-posta'), ' player@example.com');
    expect(tester.textOf('Telefon'), '555 000 00 01');
    expect(tester.textOf('Parola'), 'parola12');
  }

  testWidgets('FR-01, FR-03: boş form istek göndermez, dört alan hatası yazar', (tester) async {
    await open(tester);
    await tester.submit('Devam et');

    expect(app.fakeApi.requests, isEmpty);
    expect(tester.errorOf('Ad soyad'), 'Adını yaz.');
    expect(tester.errorOf('E-posta'), 'Geçerli bir e-posta yaz.');
    expect(tester.errorOf('Telefon'), 'Cep telefonu 5 ile başlar ve 10 hanedir.');
    expect(
      tester.errorOf('Parola'),
      'Parola en az 8 karakter olmalı; bir harf ve bir rakam içermeli.',
    );

    for (final (label, text) in [
      ('Ad soyad', 'Ö'),
      ('E-posta', 'o'),
      ('Telefon', '5'),
      ('Parola', 'p'),
    ]) {
      await tester.enter(label, text);
      await tester.pump();
      expect(tester.errorOf(label), isNull, reason: label);
    }
  });

  testWidgets('FR-04: kayıt, kod ve oturum; gövdeler 06 ile aynıdır', (tester) async {
    await open(tester);
    await register(tester);
    expect(find.text('2/2'), findsOneWidget);
    expect(
      find.textRange.ofSubstring('6 haneli kodu player@example.com adresine gönderdik.'),
      findsOne,
    );

    await tester.enterCode('012345');
    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.submit('Doğrula');

    final [registration, verification] = app.fakeApi.requests;
    expect('$registration', 'POST /api/auth/register');
    expect(registration.body, _details);
    expect('$verification', 'POST /api/auth/register/verify');
    expect(verification.body, {
      'email': 'player@example.com',
      'code': '012345',
      'password': 'parola12',
    });
    expect(app.location, AppRoutes.pitches);
    expect(app.canPop, isFalse);
    expect(await app.store.readToken(), TestApp.sessionToken);
  });

  testWidgets('FR-02: işletme sahibi seçilince alanlar kalır, kayıt İşletmem\'i açar', (
    tester,
  ) async {
    await open(tester);
    await fill(tester);
    expect(find.text(_ownerInfo), findsNothing);
    await tester.tap(
      find.descendant(of: find.byType(SegmentedPicker), matching: find.text('İşletme sahibi')),
    );
    await tester.pumpAndSettle();

    expect(find.text(_ownerInfo), findsOneWidget);
    expectFilledFirstStep(tester);

    app.fakeApi.reply(200, {'resendAfterSeconds': 60});
    await tester.submit('Devam et');
    expect(app.fakeApi.requests.single.body, {..._details, 'role': 'OWNER'});

    await tester.enterCode('012345');
    app.fakeApi.reply(200, sessionJson(Visitor.pendingOwner));
    await tester.submit('Doğrula');
    expect(app.location, AppRoutes.business);
  });

  testWidgets('returnTo: kayıttan sonra saha sayfası ilk ekranın üstünde açılır', (tester) async {
    await open(tester, returnTo: '/pitches/5');
    await register(tester);
    await tester.enterCode('012345');
    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.submit('Doğrula');

    expect(app.location, '/pitches/5');
    await app.back(tester);
    expect(app.location, AppRoutes.pitches);
  });

  testWidgets('FR-01: e-posta ve telefon çakışması birlikte görünür', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.error(
      'EMAIL_ALREADY_REGISTERED',
      status: 409,
      fields: {'email': _emailTaken, 'phone': _phoneTaken},
    );
    await tester.submit('Devam et');

    expect(tester.errorOf('E-posta'), _emailTaken);
    expect(tester.errorOf('Telefon'), _phoneTaken);
    expect(tester.errorOf('Ad soyad'), isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('EMAIL_NOT_SENT 1. adımda şerit çıkarır, "Yeniden dene" 2. adımı açar', (
    tester,
  ) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.error('EMAIL_NOT_SENT');
    await tester.submit('Devam et');
    expect(stripText('Kod gönderilemedi.'), findsOneWidget);
    expectFilledFirstStep(tester);

    app.fakeApi.reply(200, {'resendAfterSeconds': 60});
    await tester.tap(stripText('Yeniden dene'));
    await tester.pumpAndSettle();

    expect(find.text('E-postanı doğrula'), findsOneWidget);
    expect(app.fakeApi.requests.last.body, _details);
  });

  testWidgets('okunamayan kayıt cevabı sunucu hatasıdır', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.reply(200, <String, dynamic>{});
    await tester.submit('Devam et');

    expect(stripText('Bir sorun oluştu.'), findsOneWidget);
    expectFilledFirstStep(tester);
  });

  testWidgets('FR-04: süre cevaptan gelir; bitince bağlantı yeni kod ister', (tester) async {
    await open(tester);
    await register(tester, resendAfterSeconds: 46);
    // Adım geçişi beklenirken saat ilerlemiş olabilir.
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Yeni kod iste (0:4'), findsOneWidget);
    await tester.tap(find.textContaining('Yeni kod iste'));
    await tester.pump(const Duration(seconds: 46));
    expect(app.fakeApi.requests, hasLength(1));
    expect(find.text('Yeni kod iste'), findsOneWidget);

    await tester.enterCode('111111');
    app.fakeApi.error('INVALID_CODE');
    await tester.submit('Doğrula');
    expect(tester.codeError, 'Kod yanlış veya süresi dolmuş.');

    final resend = app.fakeApi.hold();
    await tester.tap(find.text('Yeni kod iste'));
    await tester.pump(const Duration(milliseconds: 10));
    expect(tester.code, isEmpty);
    expect(tester.codeError, isNull);
    // İstek sürerken bağlantıya dokunulmaz.
    await tester.tap(find.text('Yeni kod iste'));
    await tester.pump(const Duration(milliseconds: 10));
    expect(app.fakeApi.requests, hasLength(3));

    resend.reply(200, {'resendAfterSeconds': 60});
    await tester.pumpAndSettle();
    expect(app.fakeApi.requests.last.body, _details);
    expect(find.textContaining('Yeni kod iste ('), findsOneWidget);
  });

  testWidgets('yeni kod gönderilemezse 2. adımda kalınır, "Yeniden dene" yine ister', (
    tester,
  ) async {
    await open(tester);
    await register(tester, resendAfterSeconds: 0);
    app.fakeApi.error('EMAIL_NOT_SENT');
    await tester.tap(find.text('Yeni kod iste'));
    await tester.pumpAndSettle();
    expect(stripText('Kod gönderilemedi.'), findsOneWidget);
    expect(find.text('E-postanı doğrula'), findsOneWidget);

    app.fakeApi.reply(200, {'resendAfterSeconds': 60});
    await tester.tap(stripText('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(app.fakeApi.requests, hasLength(3));
    expect(find.textContaining('Yeni kod iste ('), findsOneWidget);
  });

  testWidgets('kod 6 haneden kısaysa istek gitmez; yanlış kod alanda yazar', (tester) async {
    await open(tester);
    await register(tester);
    await tester.enterCode('12345');
    await tester.submit('Doğrula');
    expect(tester.codeError, '6 haneli kodu yaz.');
    expect(app.fakeApi.requests, hasLength(1));

    await tester.enterCode('123456');
    await tester.pump();
    expect(tester.codeError, isNull);
    app.fakeApi.error('INVALID_CODE');
    await tester.submit('Doğrula');
    expect(tester.codeError, 'Kod yanlış veya süresi dolmuş.');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('geri tuşu ve geri simgesi 1. adımı dolu açar, sonra ekranı kapatır', (tester) async {
    await open(tester);
    await register(tester);
    await app.back(tester);
    expectFilledFirstStep(tester);

    // Değişen bilgi yeniden gönderilir, 2. adım yeni e-postayı yazar.
    await tester.enter('E-posta', 'baska@example.com');
    app.fakeApi.reply(200, {'resendAfterSeconds': 30});
    await tester.submit('Devam et');
    expect(find.textRange.ofSubstring('baska@example.com'), findsOne);

    await tester.tap(find.bySemanticsLabel('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);

    await app.back(tester);
    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('doğrulama sürerken geri tuşu etkisizdir', (tester) async {
    await open(tester);
    await register(tester);
    await tester.enterCode('012345');
    final verification = app.fakeApi.hold();
    await tester.submit('Doğrula', settle: false);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CodeField), findsOneWidget);
    expect(tester.code, '012345');

    verification.reply(200, sessionJson(Visitor.player));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.pitches);
  });

  testWidgets('doğrulama sürerken "Yeni kod iste" etkisizdir, yazılan kod kalır', (tester) async {
    await open(tester);
    await register(tester, resendAfterSeconds: 0);
    await tester.enterCode('012345');
    final verification = app.fakeApi.hold();
    await tester.submit('Doğrula', settle: false);

    await tester.tap(find.text('Yeni kod iste'));
    await tester.pump(const Duration(milliseconds: 10));
    expect(tester.code, '012345');

    verification.error('INVALID_CODE');
    await tester.pumpAndSettle();
    expect(app.fakeApi.requests, hasLength(2));
  });

  testWidgets('kısa ekranda yeni adım en üstten başlar', (tester) async {
    final page = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    double scrolled() => tester.state<ScrollableState>(page.first).position.pixels;

    await open(tester);
    // 2. adım da ekrana sığmaz; kaydırma yeri korunsa ortadan başlardı.
    setScreen(tester, const Size(320, 320), textScale: 2);
    await fill(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(scrolled(), greaterThan(0));

    app.fakeApi.reply(200, {'resendAfterSeconds': 60});
    await tester.submit('Devam et');
    expect(find.text('2/2'), findsOneWidget);
    expect(scrolled(), 0);
  });

  testWidgets('2. adımdaki telefon çakışması 1. adımı telefon hatasıyla açar', (tester) async {
    await open(tester);
    await register(tester);
    await tester.enterCode('012345');
    app.fakeApi.error('PHONE_ALREADY_REGISTERED', status: 409, fields: {'phone': _phoneTaken});
    await tester.submit('Doğrula');

    expectFilledFirstStep(tester);
    expect(tester.errorOf('Telefon'), _phoneTaken);
  });

  testWidgets('kayıt sürerken kapanan ekran, cevap gelince hata vermez', (tester) async {
    await open(tester);
    await fill(tester);
    final registration = app.fakeApi.hold();
    await tester.submit('Devam et', settle: false);
    await app.back(tester);
    expect(find.byType(RegisterScreen), findsNothing);

    registration.reply(200, {'resendAfterSeconds': 60});
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
