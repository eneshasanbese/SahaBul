import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/screens/account/invitation_screen.dart';
import 'package:sahabul/widgets/text/step_line.dart';

import '../../support/form_tester.dart';
import '../../support/invitation_screen.dart';
import '../../support/test_app.dart';

const _wrongCode = 'Kod yanlış veya süresi dolmuş.';
const _newPassword = 'Yeni parola';

/// Ret kodu ve durumu → simge, başlık, açıklama (docs/05 Ekran 4).
const _refusals = {
  ('INVITATION_FULL', 409): (
    LucideIcons.users,
    'Kontenjan doldu',
    'Aranan çalışan sayısı tamamlandı. Hesabında bir şey değişmedi.',
  ),
  ('OWNER_CANNOT_JOIN', 422): (
    LucideIcons.userX,
    'Daveti kabul edemezsin',
    'Bu e-postayla işletme hesabın var. İşletme hesabı çalışan olamaz.',
  ),
  ('ADMIN_CANNOT_JOIN', 422): (
    LucideIcons.userX,
    'Daveti kabul edemezsin',
    'Yönetici hesabı çalışan olamaz.',
  ),
  ('ALREADY_WORKING', 422): (
    LucideIcons.userX,
    'Daveti kabul edemezsin',
    'Zaten bir işletmede çalışıyorsun. Önce oradan ayrılman gerekiyor.',
  ),
  ('ACCOUNT_SUSPENDED', 422): (
    LucideIcons.userX,
    'Daveti kabul edemezsin',
    'Hesabın askıya alındı.',
  ),
  ('INVITATION_UNAVAILABLE', 422): (
    LucideIcons.userX,
    'Daveti kabul edemezsin',
    'Bu davet şu an kabul edilemez. Davet eden işletmeyle görüş.',
  ),
};

void main() {
  late TestApp app;

  Future<void> open(WidgetTester tester) async {
    app = await startInvitation(tester);
    await tester.openInvitation();
  }

  /// 2. adımı açar ve alanlarını doldurur.
  Future<void> openAccountStep(WidgetTester tester, {bool registers = true}) async {
    await open(tester);
    await tester.verify(app.fakeApi, registers ? 'REGISTER' : 'SET_PASSWORD');
    if (registers) await tester.enter('Telefon', '5550000001');
    await tester.enter(registers ? 'Parola' : _newPassword, 'parola12');
    app.fakeApi.requests.clear();
  }

  group('girişsiz', () {
    testWidgets('FR-67: kod doğrulanmadan telefon ve parola sorulmaz', (tester) async {
      await open(tester);
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.widget<StepLine>(find.byType(StepLine)).done, 1);
      expect(tester.descriptions, ['Davet e-postasındaki kodu gir.']);
      expect(find.text('Davet kodu'), findsOneWidget);
      expect(find.text('Telefon'), findsNothing);
      expect(find.text('Parola'), findsNothing);

      await tester.verify(app.fakeApi, 'REGISTER', email: ' $invitedEmail ');
      final request = app.fakeApi.requests.single;
      expect('$request', verifyPath);
      expect(request.body, {'email': invitedEmail, 'code': invitationCode});
      expect(find.text('2/2'), findsOneWidget);
      expect(tester.widget<StepLine>(find.byType(StepLine)).done, 2);
      expect(tester.descriptions, ['Kod doğrulandı. Şimdi telefonunu ve parolanı yaz.']);
      expect(find.text('Telefon'), findsOneWidget);
      expect(find.text('Parola'), findsOneWidget);
      expect(find.text('En az 8 karakter, bir harf ve bir rakam'), findsOneWidget);
    });

    testWidgets('FR-01, FR-03: hesabı olmayan kişi katılır, Takvim gelir', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.reply(200, sessionJson(Visitor.employee));
      await tester.submit(joinButton);

      final request = app.fakeApi.requests.single;
      expect('$request', acceptPath);
      expect(request.body, {
        'email': invitedEmail,
        'code': invitationCode,
        'phone': '+905550000001',
        'password': 'parola12',
      });
      expect(app.location, AppRoutes.calendar);
      expect(app.session.user, sessionUserOf(Visitor.employee));
      expect(await app.store.readToken(), TestApp.sessionToken);
      expect(app.canPop, isFalse);
    });

    testWidgets('FR-67: pasif hesabın sahibine yalnız yeni parola sorulur', (tester) async {
      await openAccountStep(tester, registers: false);
      expect(tester.descriptions, ['Kod doğrulandı. Şimdi yeni parolanı yaz.']);
      expect(find.text('Telefon'), findsNothing);
      expect(find.text('Parola'), findsNothing);

      app.fakeApi.reply(200, sessionJson(Visitor.employee));
      await tester.submit(joinButton);
      expect(app.fakeApi.requests.single.body, {
        'email': invitedEmail,
        'code': invitationCode,
        'password': 'parola12',
      });
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('boş ve hatalı alanlarda istek gitmez; hata alan değişince kalkar', (tester) async {
      await open(tester);
      await tester.enter('E-posta', 'calisan@example');
      await tester.enterCode('01234');
      await tester.submit('Devam et');
      expect(tester.errorOf('E-posta'), 'Geçerli bir e-posta yaz.');
      expect(tester.codeError, '6 haneli kodu yaz.');
      await tester.enter('E-posta', 'c');
      await tester.enterCode('0');
      await tester.pump();
      expect((tester.errorOf('E-posta'), tester.codeError), (null, null));
      expect(app.fakeApi.requests, isEmpty);

      await tester.verify(app.fakeApi, 'REGISTER');
      app.fakeApi.requests.clear();
      await tester.submit(joinButton);
      expect(tester.errorOf('Telefon'), 'Cep telefonu 5 ile başlar ve 10 hanedir.');
      expect(
        tester.errorOf('Parola'),
        'Parola en az 8 karakter olmalı; bir harf ve bir rakam içermeli.',
      );
      await tester.enter('Telefon', '5');
      await tester.enter('Parola', 'p');
      await tester.pump();
      expect((tester.errorOf('Telefon'), tester.errorOf('Parola')), (null, null));
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('FR-01: kayıtlı telefon 2. adımda alanın altında yazar', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.error(
        'PHONE_ALREADY_REGISTERED',
        status: 409,
        fields: {'phone': 'Bu telefon numarası kayıtlı.'},
      );
      await tester.submit(joinButton);
      expect(find.text('2/2'), findsOneWidget);
      expect(tester.errorOf('Telefon'), 'Bu telefon numarası kayıtlı.');
      expect(tester.textOf('Parola'), 'parola12');
    });

    testWidgets('backend 1. adımın alanını reddederse o adıma dönülür', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.error(
        'VALIDATION_FAILED',
        status: 400,
        fields: {'password': 'Parola çok uzun.', 'email': 'Geçerli bir e-posta yaz.'},
      );
      await tester.submit(joinButton);
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.errorOf('E-posta'), 'Geçerli bir e-posta yaz.');
    });

    testWidgets('FR-67: yanlış kod iki adımda da 1. adımda yazar, yazılanlar kalır', (
      tester,
    ) async {
      await open(tester);
      await tester.enter('E-posta', invitedEmail);
      await tester.enterCode(invitationCode);
      app.fakeApi.error('INVALID_CODE');
      await tester.submit('Devam et');
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.codeError, _wrongCode);

      await tester.verify(app.fakeApi, 'REGISTER');
      await tester.enter('Telefon', '5550000001');
      await tester.enter('Parola', 'parola12');
      app.fakeApi.error('INVALID_CODE');
      await tester.submit(joinButton);
      expect(find.text('1/2'), findsOneWidget);
      expect(tester.codeError, _wrongCode);
      expect((tester.textOf('E-posta'), tester.code), (invitedEmail, invitationCode));
    });

    testWidgets('geri tuşu 2. adımdan 1. adıma, oradan Girişe döner', (tester) async {
      await openAccountStep(tester);
      await app.back(tester);
      expect(find.text('1/2'), findsOneWidget);
      expect((tester.textOf('E-posta'), tester.code), (invitedEmail, invitationCode));
      await app.back(tester);
      expect(app.location, AppRoutes.login);
    });

    for (final MapEntry(key: (code, status), value: view) in _refusals.entries) {
      testWidgets('FR-66, FR-70: $code iki adımda da görünümünü açar', (tester) async {
        await open(tester);
        await tester.enter('E-posta', invitedEmail);
        await tester.enterCode(invitationCode);
        app.fakeApi.error(code, status: status);
        await tester.submit('Devam et');
        expect(tester.result, view);
        expect(find.text('Daveti kabul et'), findsOneWidget);
        expect(find.byType(StepLine), findsNothing);
        expect(find.textContaining('/2'), findsNothing);
        await tester.submit('Tamam');
        expect(app.location, AppRoutes.login);
        expect(tester.textOf('E-posta'), isEmpty);

        await tester.openInvitation();
        await tester.verify(app.fakeApi, 'SET_PASSWORD');
        await tester.enter(_newPassword, 'parola12');
        app.fakeApi.error(code, status: status);
        await tester.submit(joinButton);
        expect(tester.result, view);
        // Geri tuşu 1. adıma değil, önceki ekrana döner.
        await app.back(tester);
        expect(app.location, AppRoutes.login);
        expect(tester.textOf('E-posta'), isEmpty);
        expect(app.session.user, isNull);
      });
    }

    testWidgets('bağlantı hatası şeritte yazar, "Yeniden dene" son değerleri gönderir', (
      tester,
    ) async {
      await open(tester);
      await tester.enter('E-posta', 'yanlis@example.com');
      await tester.enterCode(invitationCode);
      app.fakeApi.offline();
      await tester.submit('Devam et');
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);

      await tester.enter('E-posta', invitedEmail);
      app.fakeApi.reply(200, {'nextStep': 'REGISTER'});
      await tester.retry();
      expect(app.fakeApi.requests.last.body, {'email': invitedEmail, 'code': invitationCode});
      expect(find.text('2/2'), findsOneWidget);
    });
  });

  group('oyuncu', () {
    testWidgets('FR-67: tek adımdır; kabulden sonra Giriş nedenini yazarak açılır', (tester) async {
      app = await openAsPlayer(tester);
      expect(find.byType(StepLine), findsNothing);
      expect(find.textContaining('/2'), findsNothing);
      expect(find.text('E-posta'), findsNothing);
      expect(tester.code, isEmpty);
      expect(
        find.text(
          'Kabul edince hesabın çalışan hesabına döner. Parolan değişmez, yeniden giriş yaparsın.',
        ),
        findsOneWidget,
      );

      await tester.submit(joinButton);
      expect(tester.codeError, '6 haneli kodu yaz.');
      expect(app.fakeApi.requests, isEmpty);

      await tester.enterCode(invitationCode);
      app.fakeApi.reply(204);
      await tester.submit(joinButton);
      final request = app.fakeApi.requests.single;
      expect('$request', acceptAsPlayerPath);
      expect(request.body, {'code': invitationCode});
      expect(app.session.user, isNull);
      expect(await app.store.readToken(), isNull);
      expect(app.location, AppRoutes.login);
      expect(stripText('Oturumun kapandı. Yeniden giriş yap.'), findsOneWidget);
    });

    testWidgets('yanlış kod alanda yazar', (tester) async {
      app = await openAsPlayer(tester);
      await tester.enterCode(invitationCode);
      app.fakeApi.error('INVALID_CODE');
      await tester.submit(joinButton);
      expect(tester.codeError, _wrongCode);
      expect(tester.code, invitationCode);
      expect(app.session.user, isNotNull);
    });

    testWidgets('FR-67: engeller sırasıyla listelenir, "Tamam" Hesabım\'a döner', (tester) async {
      app = await openAsPlayer(tester);
      await tester.enterCode(invitationCode);
      app.fakeApi.reply(
        409,
        blockedJson([
          blockerJson('PARTICIPATION', startsAt: '2026-12-26T18:00:00Z'),
          blockerJson('HOLD', business: 'Kuzey Spor', startsAt: '2026-12-26T21:00:00Z'),
          blockerJson('BOOKING', pitch: 'B Sahası', startsAt: '2026-12-28T17:00:00Z'),
          blockerJson('AD', startsAt: '2026-12-29T17:00:00Z'),
          blockerJson('JOIN_REQUEST', startsAt: '2027-01-01T09:00:00Z'),
        ]),
      );
      await tester.submit(joinButton);

      expect(tester.descriptions, [
        '**Daveti henüz kabul edemezsin.** Önce bunların bitmesi gerekiyor:',
      ]);
      expect(tester.records, [
        (
          LucideIcons.userCheck,
          'Katılacağın maç',
          'Merkez Halı Saha · A Sahası · Cmt 26 Ara, 21:00',
        ),
        (LucideIcons.clock, 'Ayırdığın saat', 'Kuzey Spor · A Sahası · Paz 27 Ara, 00:00'),
        (
          LucideIcons.calendar,
          'Gelecek rezervasyon',
          'Merkez Halı Saha · B Sahası · Pzt 28 Ara, 20:00',
        ),
        (LucideIcons.users, 'Açık ilan', 'Merkez Halı Saha · A Sahası · Sal 29 Ara, 20:00'),
        (LucideIcons.mail, 'Cevaplanmamış istek', 'Merkez Halı Saha · A Sahası · Cum 1 Oca, 12:00'),
      ]);
      await tester.submit('Tamam');
      expect(app.location, AppRoutes.account);
      expect(app.session.user, sessionUserOf(Visitor.player));
    });

    testWidgets('FR-66: kontenjan dolduysa görünümü çıkar, hesap değişmez', (tester) async {
      app = await openAsPlayer(tester);
      await tester.enterCode(invitationCode);
      app.fakeApi.error('INVITATION_FULL', status: 409);
      await tester.submit(joinButton);
      expect(tester.result, _refusals[('INVITATION_FULL', 409)]);
      await app.back(tester);
      expect(app.location, AppRoutes.account);
      expect(app.session.user, sessionUserOf(Visitor.player));
    });
  });

  group('cevap gelmezse', () {
    for (final (name, fail) in [
      ('bağlantı', (TestApp app) => app.fakeApi.offline()),
      ('sunucu', (TestApp app) => app.fakeApi.reply(500)),
    ]) {
      testWidgets('$name hatasından sonra tamamlanmış kabul girişle sürer', (tester) async {
        await openAccountStep(tester);
        fail(app);
        await tester.submit(joinButton);
        expect(find.text('2/2'), findsOneWidget);

        app.fakeApi.error('ALREADY_WORKING');
        app.fakeApi.reply(200, sessionJson(Visitor.employee));
        await tester.retry();
        expect(
          [for (final request in app.fakeApi.requests) '$request'],
          [acceptPath, acceptPath, loginPath],
        );
        expect(app.fakeApi.requests.last.body, {'email': invitedEmail, 'password': 'parola12'});
        expect(app.location, AppRoutes.calendar);
      });
    }

    testWidgets('parola tutmazsa neden yazar', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.offline();
      await tester.submit(joinButton);
      app.fakeApi.error('ALREADY_WORKING');
      app.fakeApi.error('INVALID_CREDENTIALS');
      await tester.retry();
      expect(tester.result, _refusals[('ALREADY_WORKING', 422)]);
      expect(app.session.user, isNull);
    });

    testWidgets('giriş de cevap alamazsa yeniden denenir', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.offline();
      await tester.submit(joinButton);
      app.fakeApi.error('ALREADY_WORKING');
      app.fakeApi.offline();
      await tester.retry();
      expect(find.text('2/2'), findsOneWidget);
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
    });

    testWidgets('yeniden deneme başka nedenle reddedilirse giriş denenmez', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.offline();
      await tester.submit(joinButton);
      app.fakeApi.error('INVALID_CODE');
      await tester.retry();
      expect(app.fakeApi.requests, hasLength(2));
      expect(tester.codeError, _wrongCode);
    });

    testWidgets('önceki deneme cevap aldıysa giriş denenmez', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.error('PHONE_ALREADY_REGISTERED', status: 409, fields: {'phone': 'Kayıtlı.'});
      await tester.submit(joinButton);
      app.fakeApi.error('ALREADY_WORKING');
      await tester.submit(joinButton);
      expect(app.fakeApi.requests, hasLength(2));
      expect(tester.result, _refusals[('ALREADY_WORKING', 422)]);
    });

    testWidgets('kod yeniden doğrulandıysa önceki deneme sayılmaz', (tester) async {
      await openAccountStep(tester);
      app.fakeApi.offline();
      await tester.submit(joinButton);
      await app.back(tester);
      // Şerit kapanınca düğme açılır.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.verify(app.fakeApi, 'REGISTER', email: 'diger@example.com');
      app.fakeApi.error('ALREADY_WORKING');
      await tester.submit(joinButton);
      expect('${app.fakeApi.requests.last}', acceptPath);
      expect(tester.result, _refusals[('ALREADY_WORKING', 422)]);
    });

    testWidgets('oyuncunun tamamlanmış kabulünde 401 Girişi açar', (tester) async {
      app = await openAsPlayer(tester);
      await tester.enterCode(invitationCode);
      app.fakeApi.offline();
      await tester.submit(joinButton);
      expect(app.location, AppRoutes.invitation);

      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      await tester.retry();
      expect(app.location, AppRoutes.login);
      expect(stripText('Oturumun kapandı. Yeniden giriş yap.'), findsOneWidget);
    });
  });

  testWidgets('kabul isteği sürerken geri tuşu ve geri simgesi çalışmaz', (tester) async {
    await openAccountStep(tester);
    final guestReply = app.fakeApi.hold();
    await tester.submit(joinButton, settle: false);
    expect(tester.isBusy(joinButton), isTrue);
    await tester.binding.handlePopRoute();
    await tester.tap(find.bySemanticsLabel('Geri'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2/2'), findsOneWidget);
    guestReply.error('INVITATION_FULL', status: 409);
    await tester.pumpAndSettle();
    await tester.submit('Tamam');

    await app.logIn(tester, Visitor.player);
    await app.push(tester, AppRoutes.invitation);
    await tester.enterCode(invitationCode);
    final playerReply = app.fakeApi.hold();
    await tester.submit(joinButton, settle: false);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(InvitationScreen), findsOneWidget);
    playerReply.reply(204);
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
  });

  testWidgets('kod doğrulanırken ekran kapatılırsa cevap kullanılmaz', (tester) async {
    await open(tester);
    await tester.enter('E-posta', invitedEmail);
    await tester.enterCode(invitationCode);
    final reply = app.fakeApi.hold();
    await tester.submit('Devam et', settle: false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
    reply.error('INVITATION_FULL', status: 409);
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
    expect(tester.textOf('E-posta'), isEmpty);
  });
}
