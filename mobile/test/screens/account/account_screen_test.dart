import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/screens/account/account_screen.dart';
import 'package:sahabul/screens/account/login_screen.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _expiredText = 'Oturumun kapandı. Yeniden giriş yap.';

void main() {
  late TestApp app;

  /// Hesabım'ı açar; [account] arkadaki yenilemenin cevabıdır.
  Future<void> open(
    WidgetTester tester, {
    Visitor visitor = Visitor.player,
    Map<String, dynamic>? account,
  }) async {
    setScreen(tester, const Size(360, 740));
    app = TestApp(screens: screenBuilders);
    await app.pump(tester);
    await app.logIn(tester, visitor);
    app.fakeApi.reply(200, account ?? accountJson(visitor));
    await app.go(tester, AppRoutes.account);
    expect('${app.fakeApi.requests.single}', 'GET /api/account');
    app.fakeApi.requests.clear();
  }

  Future<void> tapRow(WidgetTester tester, String text) async {
    await tester.tap(find.widgetWithText(AppRow, text));
    await tester.pumpAndSettle();
  }

  const common = ['Parolayı değiştir', 'Tema', 'Çıkış yap'];
  const rows = {
    Visitor.player: [
      'Adı değiştir',
      'Telefonu değiştir',
      'Parolayı değiştir',
      'Çalışan davetini kabul et',
      'Tema',
      'Çıkış yap',
    ],
    Visitor.pendingOwner: ['Adı değiştir', 'Telefonu değiştir', ...common],
    Visitor.owner: ['İşletmem', 'Çalışanlar', 'Adı değiştir', 'Telefonu değiştir', ...common],
    Visitor.employee: ['Adı değiştir', 'Telefonu değiştir', ...common],
    Visitor.admin: common,
  };
  const roleNames = {
    Visitor.player: 'Oyuncu',
    Visitor.pendingOwner: 'İşletme sahibi',
    Visitor.owner: 'İşletme sahibi',
    Visitor.employee: 'Çalışan',
    Visitor.admin: 'Sistem yöneticisi',
  };
  for (final MapEntry(key: visitor, value: expected) in rows.entries) {
    testWidgets('${visitor.name}: bilgiler ve satırlar docs/05\'teki gibidir', (tester) async {
      await open(tester, visitor: visitor);
      final user = sessionUserOf(visitor);

      expect(find.text(user.fullName), findsOneWidget);
      expect(find.text(roleNames[visitor]!), findsOneWidget);
      expect(find.text(user.email), findsOneWidget);
      expect(find.text('Telefon'), visitor == Visitor.admin ? findsNothing : findsOneWidget);
      expect(
        find.text('+90 555 000 00 01'),
        visitor == Visitor.admin ? findsNothing : findsOneWidget,
      );
      expect([
        for (final row in tester.widgetList<AppRow>(find.byType(AppRow))) row.text,
      ], expected);
    });
  }

  testWidgets('satırlar kendi ekranını açar', (tester) async {
    await open(tester, visitor: Visitor.owner);
    for (final (label, path) in [
      ('İşletmem', AppRoutes.accountBusiness),
      ('Çalışanlar', AppRoutes.employees),
    ]) {
      await tapRow(tester, label);
      expect(app.location, path);
      app.fakeApi.reply(200, accountJson(Visitor.owner));
      await app.back(tester);
    }
  });

  testWidgets('oyuncu davet satırından Daveti kabul et\'i açar', (tester) async {
    await open(tester);
    await tapRow(tester, 'Çalışan davetini kabul et');
    expect(app.location, AppRoutes.invitation);
    app.fakeApi.reply(200, accountJson(Visitor.player));
    await app.back(tester);
    expect(app.location, AppRoutes.account);
  });

  group('yenileme', () {
    testWidgets('ekran açılınca ve ekrana dönünce bilgiler yenilenir', (tester) async {
      await open(tester, account: {...accountJson(Visitor.player), 'fullName': 'Yeni Ad'});
      expect(find.text('Yeni Ad'), findsOneWidget);

      await app.go(tester, AppRoutes.ads);
      app.fakeApi.reply(200, {...accountJson(Visitor.player), 'fullName': 'Daha Yeni Ad'});
      await app.go(tester, AppRoutes.account);
      expect(find.text('Daha Yeni Ad'), findsOneWidget);
    });

    testWidgets('yenilenemezse eski bilgiler kalır, hata çıkmaz', (tester) async {
      await open(tester);
      await app.go(tester, AppRoutes.ads);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.account);

      expect(find.text('Örnek Oyuncu'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('onaylanan sahibin menüsü değişir, Takvim açılır', (tester) async {
      setScreen(tester, const Size(360, 740));
      app = TestApp(screens: screenBuilders);
      await app.pump(tester);
      await app.logIn(tester, Visitor.pendingOwner);
      app.fakeApi.reply(200, accountJson(Visitor.owner));
      await app.go(tester, AppRoutes.account);

      expect(app.location, AppRoutes.calendar);
      expect(find.text('Raporlar'), findsOneWidget);
    });

    testWidgets('eski oturumun geç gelen cevabı yeni oturuma yazılmaz', (tester) async {
      await open(tester);
      await app.go(tester, AppRoutes.ads);
      final late = app.fakeApi.hold();
      await app.go(tester, AppRoutes.account);
      await app.session.close();
      await tester.pumpAndSettle();
      await app.session.open('yeni', sessionUserOf(Visitor.employee));
      await tester.pumpAndSettle();

      late.reply(200, accountJson(Visitor.player));
      await tester.pumpAndSettle();
      expect(app.session.user, sessionUserOf(Visitor.employee));
    });

    testWidgets('ad değiştikten sonra gelen eski cevap yeni adı ezmez', (tester) async {
      await open(tester);
      await app.go(tester, AppRoutes.ads);
      final late = app.fakeApi.hold();
      await app.go(tester, AppRoutes.account);
      await tapRow(tester, 'Adı değiştir');
      await tester.enter('Ad soyad', 'Yeni Ad');
      app.fakeApi.reply(200, {...accountJson(Visitor.player), 'fullName': 'Yeni Ad'});
      await tester.submit('Kaydet');

      late.reply(200, accountJson(Visitor.player));
      await tester.pumpAndSettle();
      expect(find.text('Yeni Ad'), findsOneWidget);
    });
  });

  group('pencereler', () {
    testWidgets('FR-08: ad değişince pencere kapanır, ekrandaki ad değişir', (tester) async {
      await open(tester);
      await tapRow(tester, 'Adı değiştir');
      expect(tester.textOf('Ad soyad'), 'Örnek Oyuncu');

      await tester.enter('Ad soyad', '  ');
      await tester.submit('Kaydet');
      expect(tester.errorOf('Ad soyad'), 'Adını yaz.');
      expect(app.fakeApi.requests, isEmpty);

      await tester.enter('Ad soyad', ' Yeni Ad ');
      await tester.pump();
      expect(tester.errorOf('Ad soyad'), isNull);
      app.fakeApi.reply(200, {...accountJson(Visitor.player), 'fullName': 'Yeni Ad'});
      await tester.submit('Kaydet');

      final request = app.fakeApi.requests.single;
      expect('$request', 'PUT /api/account/name');
      expect(request.body, {'fullName': 'Yeni Ad'});
      expect(find.byType(SheetFrame), findsNothing);
      expect(find.text('Yeni Ad'), findsOneWidget);
      expect(app.location, AppRoutes.account);
    });

    testWidgets('FR-08: dolu telefon alanda yazar, yeni telefon ekrana gelir', (tester) async {
      await open(tester);
      await tapRow(tester, 'Telefonu değiştir');
      expect(tester.textOf('Telefon'), '555 000 00 01');

      await tester.enter('Telefon', '555000000');
      await tester.submit('Kaydet');
      expect(tester.errorOf('Telefon'), 'Cep telefonu 5 ile başlar ve 10 hanedir.');

      await tester.enter('Telefon', '5550000002');
      app.fakeApi.error(
        'PHONE_ALREADY_REGISTERED',
        status: 409,
        fields: {'phone': 'Bu telefon kayıtlı.'},
      );
      await tester.submit('Kaydet');
      expect(tester.errorOf('Telefon'), 'Bu telefon kayıtlı.');

      app.fakeApi.reply(200, {...accountJson(Visitor.player), 'phone': '+905550000003'});
      await tester.enter('Telefon', '5550000003');
      await tester.submit('Kaydet');
      expect('${app.fakeApi.requests.last}', 'PUT /api/account/phone');
      expect(app.fakeApi.requests.last.body, {'phone': '+905550000003'});
      expect(find.byType(SheetFrame), findsNothing);
      expect(find.text('+90 555 000 00 03'), findsOneWidget);
    });

    testWidgets('FR-03, FR-08: yanlış mevcut parola alanda yazar, doğrusuyla değişir', (
      tester,
    ) async {
      await open(tester);
      await tapRow(tester, 'Parolayı değiştir');
      await tester.submit('Parolayı değiştir');
      expect(tester.errorOf('Mevcut parola'), 'Mevcut parolanı yaz.');
      expect(
        tester.errorOf('Yeni parola'),
        'Parola en az 8 karakter olmalı; bir harf ve bir rakam içermeli.',
      );
      expect(app.fakeApi.requests, isEmpty);

      // Eski parola FR-03'e uymak zorunda değildir.
      await tester.enter('Mevcut parola', 'eski');
      await tester.enter('Yeni parola', 'yeniparola1');
      await tester.pump();
      expect(tester.errorOf('Mevcut parola'), isNull);
      expect(tester.errorOf('Yeni parola'), isNull);
      app.fakeApi.error(
        'WRONG_CURRENT_PASSWORD',
        fields: {'currentPassword': 'Mevcut parola yanlış.'},
      );
      await tester.submit('Parolayı değiştir');
      expect(tester.errorOf('Mevcut parola'), 'Mevcut parola yanlış.');

      app.fakeApi.reply(204);
      await tester.submit('Parolayı değiştir');
      final request = app.fakeApi.requests.last;
      expect('$request', 'PUT /api/account/password');
      expect(request.body, {'currentPassword': 'eski', 'newPassword': 'yeniparola1'});
      expect(find.byType(SheetFrame), findsNothing);
      expect(app.session.token, TestApp.sessionToken);
    });

    testWidgets('bağlantı hatası pencerede yazar; istek sürerken pencere kapanmaz', (tester) async {
      await open(tester);
      await tapRow(tester, 'Adı değiştir');
      await tester.enter('Ad soyad', 'Yeni Ad');
      expect(tester.testTextInput.isVisible, isTrue);
      final change = app.fakeApi.hold();
      await tester.submit('Kaydet', settle: false);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SheetFrame), findsOneWidget);

      change.offline();
      await tester.pumpAndSettle();
      expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.submit('Kaydet');
      expect(find.text('Bir sorun oluştu. Yeniden dene.'), findsOneWidget);
    });

    testWidgets('pencere açıkken 401 gelirse Giriş ve oturum düşmesi şeridi görünür', (
      tester,
    ) async {
      await open(tester);
      await tapRow(tester, 'Adı değiştir');
      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      await tester.tap(tester.button('Kaydet'));
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.textContaining('Bir sorun oluştu.'), findsNothing, reason: '$frame. kare');
      }

      expect(find.byType(SheetFrame), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(stripText(_expiredText), findsOneWidget);
      expect(await app.store.readToken(), isNull);
    });
  });

  testWidgets('FR-74: tema seçilince hemen uygulanır, çıkıştan sonra da geçerlidir', (
    tester,
  ) async {
    await open(tester);
    Brightness brightness() => Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    String? value() => tester.widget<AppRow>(find.widgetWithText(AppRow, 'Tema')).value;
    expect(brightness(), Brightness.light);
    expect(value(), 'Telefon ayarına uy');

    await tapRow(tester, 'Tema');
    final options = tester.widgetList<OptionRow>(find.byType(OptionRow));
    expect(
      [for (final option in options) (option.text, option.selected)],
      [('Telefon ayarına uy', true), ('Açık', false), ('Karanlık', false)],
    );
    await tester.tap(find.text('Karanlık'));
    await tester.pumpAndSettle();
    expect(find.byType(OptionRow), findsNothing);
    expect(brightness(), Brightness.dark);
    expect(value(), 'Karanlık');

    // Telefonun teması da açıktır; görünüm aynı kalsa da satırın değeri değişir.
    await tapRow(tester, 'Tema');
    await tester.tap(find.text('Açık'));
    await tester.pumpAndSettle();
    expect(value(), 'Açık');
    await tapRow(tester, 'Tema');
    await tester.tap(find.text('Telefon ayarına uy'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
    expect(value(), 'Telefon ayarına uy');
    await tapRow(tester, 'Tema');
    await tester.tap(find.text('Karanlık'));
    await tester.pumpAndSettle();

    // Seçmeden kapatmak temayı değiştirmez.
    await tapRow(tester, 'Tema');
    await app.back(tester);
    expect(value(), 'Karanlık');

    app.fakeApi.reply(204);
    await tapRow(tester, 'Çıkış yap');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(brightness(), Brightness.dark);
    expect(await app.store.readTheme(), 'dark');
  });

  group('FR-06: çıkış', () {
    testWidgets('oturumu backend\'de kapatır, anahtarı siler, şeritsiz Giriş açar', (tester) async {
      await open(tester);
      final logout = app.fakeApi.hold();
      await tester.tap(find.text('Çıkış yap'));
      await tester.pump(const Duration(milliseconds: 10));
      expect(tester.widget<AppRow>(find.widgetWithText(AppRow, 'Çıkış yap')).busy, isTrue);
      expect(await app.store.readToken(), TestApp.sessionToken);

      logout.reply(204);
      await tester.pumpAndSettle();
      final request = app.fakeApi.requests.single;
      expect('$request', 'POST /api/auth/logout');
      expect(request.authorization, 'Bearer ${TestApp.sessionToken}');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(app.canPop, isFalse);
      expect(await app.store.readToken(), isNull);
    });

    testWidgets('bağlantı yoksa oturum sürer; "Yeniden dene" çıkar', (tester) async {
      await open(tester);
      app.fakeApi.offline();
      await tapRow(tester, 'Çıkış yap');
      expect(find.byType(AccountScreen), findsOneWidget);
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(await app.store.readToken(), TestApp.sessionToken);

      app.fakeApi.reply(204);
      await tester.tap(stripText('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('401: Giriş yalnız oturum düşmesi şeridiyle açılır', (tester) async {
      await open(tester);
      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      await tester.tap(find.text('Çıkış yap'));
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Bir sorun oluştu.'), findsNothing, reason: '$frame. kare');
      }
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(stripText(_expiredText), findsOneWidget);
    });
  });
}
