import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/screens/account/login_screen.dart';
import 'package:sahabul/screens/account/register_screen.dart';
import 'package:sahabul/widgets/buttons/secondary_button_pair.dart';

import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _pitch = '/pitches/5?date=2026-12-26&hour=21';

void main() {
  late TestApp app;

  Future<void> open(WidgetTester tester, {String? returnTo}) async {
    setScreen(tester, const Size(360, 640));
    app = TestApp(screens: screenBuilders);
    await app.pump(tester);
    if (returnTo == null) return;
    await app.go(tester, AppRoutes.pitches);
    await app.push(tester, returnTo);
    await app.push(tester, AppRoutes.loginThen(returnTo));
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enter('E-posta', ' player@example.com ');
    await tester.enter('Parola', ' parola12');
  }

  testWidgets('FR-06: giriş oturumu açar ve anahtarı saklar', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.submit('Giriş yap');

    final request = app.fakeApi.requests.single;
    expect('$request', 'POST /api/auth/login');
    // E-postanın kenar boşlukları atılır, parolaya dokunulmaz.
    expect(request.body, {'email': 'player@example.com', 'password': ' parola12'});
    expect(app.location, AppRoutes.pitches);
    expect(app.session.user, sessionUserOf(Visitor.player));
    expect(await app.store.readToken(), TestApp.sessionToken);
  });

  testWidgets('boş form istek göndermez, iki hata yazar; hata alan değişince kalkar', (
    tester,
  ) async {
    await open(tester);
    await tester.submit('Giriş yap');

    expect(app.fakeApi.requests, isEmpty);
    expect(tester.errorOf('E-posta'), 'Geçerli bir e-posta yaz.');
    expect(tester.errorOf('Parola'), 'Parolanı yaz.');

    await tester.enter('E-posta', 'p');
    await tester.pump();
    expect(tester.errorOf('E-posta'), isNull);
    expect(tester.errorOf('Parola'), 'Parolanı yaz.');
  });

  const blocked = {
    'INVALID_CREDENTIALS': 'E-posta veya parola yanlış.',
    'ACCOUNT_LOCKED': 'Çok fazla yanlış deneme yapıldı. 15 dakika sonra yeniden dene.',
    'ACCOUNT_UNVERIFIED': 'Kaydın tamamlanmadı. Aynı e-postayla yeniden kayıt ol.',
    'ACCOUNT_PASSIVE':
        'Hesabın kapalı. Aynı e-postayla yeniden kayıt ol veya yeni bir davet kabul et.',
    'ACCOUNT_SUSPENDED': 'Hesabın askıya alındı.',
  };
  for (final MapEntry(key: code, value: text) in blocked.entries) {
    testWidgets('FR-05, FR-07: $code iki alanı hatalı yapar', (tester) async {
      await open(tester);
      for (final changed in ['E-posta', 'Parola']) {
        await fill(tester);
        app.fakeApi.error(code);
        await tester.submit('Giriş yap');

        expect(tester.errorOf('E-posta'), '');
        expect(tester.errorOf('Parola'), text);
        expect(find.byType(SnackBar), findsNothing);

        await tester.enter(changed, 'x');
        await tester.pump();
        expect(tester.errorOf('E-posta'), isNull, reason: '$changed değişti');
        expect(tester.errorOf('Parola'), isNull, reason: '$changed değişti');
      }
    });
  }

  testWidgets('backend\'in alan hataları alanlara yazılır', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.error(
      'VALIDATION_FAILED',
      status: 400,
      fields: {'email': 'Geçerli bir e-posta yaz.'},
    );
    await tester.submit('Giriş yap');

    expect(tester.errorOf('E-posta'), 'Geçerli bir e-posta yaz.');
    expect(tester.errorOf('Parola'), isNull);
  });

  testWidgets('bağlantı hatasında şerit çıkar, "Yeniden dene" aynı isteği gönderir', (
    tester,
  ) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.offline();
    await tester.submit('Giriş yap');
    expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
    expect(tester.textOf('Parola'), ' parola12');

    app.fakeApi.reply(500);
    await tester.tap(stripText('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(stripText('Bir sorun oluştu.'), findsOneWidget);

    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.tap(stripText('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.pitches);

    final [first, second, third] = app.fakeApi.requests;
    expect(second.body, first.body);
    expect(third.body, first.body);
  });

  testWidgets('"Yeniden dene" alanlarda o an yazan değerleri gönderir', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.offline();
    await tester.submit('Giriş yap');

    await tester.enter('Parola', 'baskaparola1');
    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.tap(stripText('Yeniden dene'));
    await tester.pumpAndSettle();

    expect(app.fakeApi.requests.last.body, {
      'email': 'player@example.com',
      'password': 'baskaparola1',
    });
  });

  testWidgets('yeni denemede eski hata yazısı kalkar', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi.error('INVALID_CREDENTIALS');
    await tester.submit('Giriş yap');

    app.fakeApi.offline();
    await tester.submit('Giriş yap');

    expect(tester.errorOf('Parola'), isNull);
    expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
  });

  testWidgets('istek sürerken klavye kapanır, düğme ikinci istek göndermez', (tester) async {
    await open(tester);
    await fill(tester);
    expect(tester.testTextInput.isVisible, isTrue);
    final login = app.fakeApi.hold();
    await tester.submit('Giriş yap', settle: false);

    expect(tester.testTextInput.isVisible, isFalse);
    expect(tester.isBusy('Giriş yap'), isTrue);
    await tester.submit('Giriş yap', settle: false);
    expect(app.fakeApi.requests, hasLength(1));

    login.error('INVALID_CREDENTIALS');
    await tester.pumpAndSettle();
    expect(tester.isBusy('Giriş yap'), isFalse);
  });

  testWidgets('kapanan ekranın geç gelen cevabı oturum açmaz', (tester) async {
    await open(tester);
    await fill(tester);
    final login = app.fakeApi.hold();
    await tester.submit('Giriş yap', settle: false);
    await tester.tap(find.text('Sahalara göz at'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);

    login.reply(200, sessionJson(Visitor.player));
    await tester.pumpAndSettle();

    expect(app.session.user, isNull);
    expect(await app.store.readToken(), isNull);
  });

  testWidgets('returnTo: girişten sonra saha sayfası, geri tuşuyla Saha arama', (tester) async {
    await open(tester, returnTo: _pitch);
    await fill(tester);
    app.fakeApi.reply(200, sessionJson(Visitor.player));
    await tester.submit('Giriş yap');
    expect(app.location, _pitch);

    await app.back(tester);
    expect(app.location, AppRoutes.pitches);
    expect(app.canPop, isFalse);
  });

  testWidgets('returnTo "Kayıt ol" ile kayıt ekranına taşınır', (tester) async {
    await open(tester, returnTo: _pitch);
    // Satırın bağlantısı, ortalı yazının sonundadır.
    await tester.tapOnText(find.textRange.ofSubstring('Kayıt ol'));
    await tester.pumpAndSettle();

    expect(tester.widget<RegisterScreen>(find.byType(RegisterScreen)).returnTo, _pitch);
    await app.back(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('bağlantılar ve düğmeler kendi ekranını açar', (tester) async {
    await open(tester);
    await tester.tapOnText(find.textRange.ofSubstring('Kayıt ol'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.register);
    await app.back(tester);

    for (final (label, path) in [
      ('Parolamı unuttum', AppRoutes.passwordReset),
      ('Davet kodum var', AppRoutes.invitation),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(app.location, path);
      await app.back(tester);
      expect(app.location, AppRoutes.login);
    }

    await tester.tap(find.text('Sahalara göz at'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.pitches);
  });

  testWidgets('oturum düşmesi şeridi düğme çiftinin 12 üstünde ve bir kez çıkar', (tester) async {
    await open(tester);
    await app.logIn(tester, Visitor.player);
    await app.session.expire(TestApp.sessionToken);
    await tester.pumpAndSettle();

    final strip = stripText('Oturumun kapandı. Yeniden giriş yap.');
    expect(strip, findsOneWidget);
    final box = find.descendant(of: find.byType(SnackBar), matching: find.byType(Material));
    expect(
      tester.getTopLeft(find.byType(SecondaryButtonPair)).dy - tester.getBottomLeft(box.first).dy,
      12,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sahalara göz at'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(strip, findsNothing);
  });

  group('durum çubuğu', () {
    Brightness statusBarIcons() => SystemChrome.latestStyle!.statusBarIconBrightness!;

    testWidgets('simgeleri Giriş\'te açık, açık temadaki Kayıt\'ta koyudur', (tester) async {
      setSystemBars(tester, top: 24, bottom: 24);
      await open(tester);
      expect(statusBarIcons(), Brightness.light);
      expect(SystemChrome.latestStyle!.systemNavigationBarIconBrightness, Brightness.dark);

      await app.push(tester, AppRoutes.register);
      expect(statusBarIcons(), Brightness.dark);
    });

    testWidgets('kısa ekranda başlık kayınca simgeler koyulaşır', (tester) async {
      await open(tester);
      setScreen(tester, const Size(320, 400), textScale: 2);
      setSystemBars(tester, top: 24);
      await tester.pumpAndSettle();
      expect(statusBarIcons(), Brightness.light);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(statusBarIcons(), Brightness.dark);
    });
  });
}
