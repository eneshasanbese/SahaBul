import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/buttons/icon_link.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/form_tester.dart';
import '../../support/staff_json.dart';
import '../../support/staff_screen.dart';
import '../../support/test_app.dart';

const _emptyCount = 'Kaç çalışan aradığını yaz.';
const _bigCount = 'Aradığın sayı, davet ettiğin kişi sayısından fazla olamaz.';
const _repeated = 'Bu e-posta listede iki kez var.';
const _notSent = 'Davet gönderilemedi. Yeniden dene.';
const _offline = 'Bağlantı kurulamadı. Yeniden dene.';
const _addPerson = 'Kişi ekle';

/// Çalışan davet formu (FR-13).
void main() {
  late TestApp app;
  final old = invitationJson(6, {
    'recipients': [recipientJson(1, 'Eski Kişi', 'eski@example.com', 'NOT_SENT')],
  });
  final before = staffJson(invitations: [old]);

  /// Yeni davet listenin başındadır.
  Map<String, dynamic> withNew([Map<String, dynamic> changes = const {}]) =>
      staffJson(invitations: [invitationJson(7, changes), old]);

  Future<void> open(WidgetTester tester) async => app = await openStaff(tester, before);

  testWidgets('iki kişilik davet kırpılmış değerlerle gider, kartı başa gelir', (tester) async {
    await open(tester);
    await tester.submit(openInvite);
    expect(
      find.text(
        'Her kişiye 6 haneli kod gider; davet 7 gün geçerlidir. İlk kabul edenler, aradığın sayı '
        'dolana kadar çalışan olur.',
      ),
      findsOneWidget,
    );
    expect(tester.personForms, ['1. kişi']);
    expect(find.text('ad@ornek.com'), findsOneWidget);
    await app.back(tester);
    expect(app.fakeApi.requests, isEmpty);

    await tester.fillInvite();
    app.fakeApi.reply(201, withNew());
    await tester.submit(sendInvite);
    final request = app.fakeApi.requests.single;
    expect('$request', invitePath);
    expect(request.body, {
      'wantedCount': 1,
      'people': [
        {'fullName': 'Selin Ak', 'email': 'selin@example.com'},
        {'fullName': 'Can Su', 'email': 'can@example.com'},
      ],
    });
    expect(tester.sheetOpen, isFalse);
    expect(tester.recipients.first, ('Selin Ak', 'Bekliyor'));
    expect(tester.invitations, hasLength(2));
    // Önceki davetin kodu gitmeyen kişisi sayılmaz.
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('boş form istek göndermez, bütün hataları yazar', (tester) async {
    await open(tester);
    await tester.submit(openInvite);
    await tester.submit(sendInvite);
    expect(tester.errorOf(countLabel), _emptyCount);
    expect(tester.personError(1, 'Ad soyad'), 'Adını yaz.');
    expect(tester.personError(1, 'E-posta'), 'Geçerli bir e-posta yaz.');

    await tester.enter(countLabel, '0');
    await tester.fillPerson(1, name: 'S', email: 's');
    expect(tester.errorOf(countLabel), isNull);
    expect(tester.personError(1, 'Ad soyad'), isNull);
    expect(tester.personError(1, 'E-posta'), isNull);

    await tester.fillPerson(1, name: 'a' * 101, email: 'selin@example');
    await tester.submit(sendInvite);
    expect(tester.errorOf(countLabel), _emptyCount);
    expect(tester.personError(1, 'Ad soyad'), 'Ad en çok 100 karakter olabilir.');
    expect(tester.personError(1, 'E-posta'), 'Geçerli bir e-posta yaz.');
    expect(app.fakeApi.requests, isEmpty);

    // İstek gitmediği için kapanan pencere listeyi yenilemez.
    await app.back(tester);
    expect(app.fakeApi.requests, isEmpty);
  });

  testWidgets('sayı alanı yalnız rakam ve en çok 2 hane alır', (tester) async {
    await open(tester);
    await tester.submit(openInvite);
    await tester.enter(countLabel, 'a1b23');
    expect(tester.textOf(countLabel), '12');
  });

  testWidgets('aranan sayı kişi sayısını aşamaz; kişi eklenince hata silinir', (tester) async {
    await open(tester);
    await tester.submit(openInvite);
    await tester.enter(countLabel, '2');
    await tester.fillPerson(1, name: 'Selin Ak', email: 'selin@example.com');
    await tester.submit(sendInvite);
    expect(tester.errorOf(countLabel), _bigCount);
    await tester.addPerson();
    expect(tester.errorOf(countLabel), isNull);

    await tester.fillPerson(2, name: 'Can Su', email: 'can@example.com');
    app.fakeApi.reply(201, withNew());
    await tester.submit(sendInvite);
    expect(app.fakeApi.sentRequests, [invitePath]);
  });

  testWidgets('yalnız harfi farklı e-posta da yinelenmiştir; ikinci satırda yazar', (tester) async {
    await open(tester);
    await tester.fillInvite();
    await tester.fillPerson(2, email: 'SELIN@example.com ');
    await tester.submit(sendInvite);
    expect(tester.personError(1, 'E-posta'), isNull);
    expect(tester.personError(2, 'E-posta'), _repeated);
    expect(app.fakeApi.requests, isEmpty);
  });

  testWidgets('10. kişiden sonra "Kişi ekle", tek satırda silme düğmesi yoktur', (tester) async {
    await open(tester);
    await tester.submit(openInvite);
    expect(find.bySemanticsLabel('1. kişi, sil'), findsNothing);
    for (var count = 2; count <= 10; count++) {
      expect(find.widgetWithText(IconLink, _addPerson), findsOneWidget);
      await tester.addPerson();
    }
    expect(tester.personForms, hasLength(10));
    expect(find.widgetWithText(IconLink, _addPerson), findsNothing);
    await tester.removePerson(10);
    expect(find.widgetWithText(IconLink, _addPerson), findsOneWidget);
  });

  testWidgets('silinen satır hatasını da götürür, kalanlar yerinde durur', (tester) async {
    await open(tester);
    await tester.submit(openInvite);
    await tester.enter(countLabel, '1');
    await tester.addPerson();
    await tester.fillPerson(2, name: 'Can Su', email: 'can@example.com');
    await tester.submit(sendInvite);
    expect(tester.personError(1, 'Ad soyad'), 'Adını yaz.');

    await tester.removePerson(1);
    expect(tester.personForms, ['1. kişi']);
    expect(tester.personText(1, 'Ad soyad'), 'Can Su');
    expect(tester.personError(1, 'Ad soyad'), isNull);
    app.fakeApi.reply(201, withNew());
    await tester.submit(sendInvite);
    expect(app.fakeApi.sentRequests, [invitePath]);
  });

  testWidgets('ilk hatalı alana kayar', (tester) async {
    app = await openStaff(tester, before, size: const Size(360, 640));
    await tester.submit(openInvite);
    await tester.enter(countLabel, '1');
    await tester.fillPerson(1, name: 'Selin Ak', email: 'selin');
    for (var number = 2; number <= 5; number++) {
      await tester.addPerson();
    }
    final title = tester.getRect(find.text(openInvite).last);
    final button = tester.getRect(tester.button(sendInvite));
    void expectVisible(Finder field) {
      final rect = tester.getRect(field);
      expect(rect.top, greaterThanOrEqualTo(title.bottom));
      expect(rect.bottom, lessThanOrEqualTo(button.top));
    }

    final email = find.descendant(of: tester.personForm(1), matching: tester.fieldOf('E-posta'));
    await tester.submit(sendInvite);
    expectVisible(email);

    await tester.enter(countLabel, '');
    await tester.ensureVisible(tester.personForm(5));
    await tester.pumpAndSettle();
    await tester.submit(sendInvite);
    expectVisible(tester.fieldOf(countLabel));
  });

  testWidgets('backend\'in hataları gönderilen sıradaki satıra yazılır', (tester) async {
    await open(tester);
    await tester.fillInvite();
    app.fakeApi.error(
      'ALREADY_EMPLOYEE',
      status: 409,
      fields: {'people[1].email': 'Bu kişi zaten çalışanın.', 'wantedCount': _bigCount},
    );
    await tester.submit(sendInvite);
    expect(tester.sheetOpen, isTrue);
    expect(tester.personError(1, 'E-posta'), isNull);
    expect(tester.personError(2, 'E-posta'), 'Bu kişi zaten çalışanın.');
    expect(tester.errorOf(countLabel), _bigCount);
    expect(tester.widget<SheetFrame>(find.byType(SheetFrame)).error, isNull);
  });

  testWidgets('ekranda karşılığı olmayan alan hatası düğmenin üstünde yazar', (tester) async {
    await open(tester);
    await tester.fillInvite();
    app.fakeApi.error(
      'VALIDATION_FAILED',
      status: 400,
      fields: {
        'people': 'En çok 10 kişi davet edilir.',
        'people[5].email': 'x',
        'people[0].x': 'x',
      },
    );
    await tester.submit(sendInvite);
    expect(find.text('Bir sorun oluştu. Yeniden dene.'), findsOneWidget);
  });

  testWidgets('kod hiç kimseye gitmezse pencere açık kalır, kapanınca liste yenilenir', (
    tester,
  ) async {
    await open(tester);
    await tester.fillInvite();
    app.fakeApi.error('INVITATION_NOT_SENT');
    await tester.submit(sendInvite);
    expect(find.text(_notSent), findsOneWidget);
    expect(tester.personText(2, 'Ad soyad'), 'Can Su');

    // Davet kaydedilmedi; yeniden denerken liste sorulmaz.
    app.fakeApi.error('INVITATION_NOT_SENT');
    await tester.submit(sendInvite);
    expect(app.fakeApi.sentRequests, [invitePath, invitePath]);

    app.fakeApi.reply(200, before);
    await app.back(tester);
    expect(app.fakeApi.sentRequests, [invitePath, invitePath, staffPath]);
  });

  testWidgets('kod yalnız birine gitmezse pencere kapanır, o kişi işaretlenir', (tester) async {
    await open(tester);
    await tester.fillInvite();
    app.fakeApi.reply(
      201,
      withNew({
        'recipients': [selinJson('NOT_SENT'), canJson()],
      }),
    );
    await tester.submit(sendInvite);
    expect(tester.sheetOpen, isFalse);
    expect(tester.recipients, [
      ('Selin Ak', 'Kod gitmedi'),
      ('Can Su', 'Bekliyor'),
      ('Eski Kişi', 'Kod gitmedi'),
    ]);
    expect(stripText('1 kişiye kod gönderilemedi.'), findsOneWidget);

    await tester.openPerson('Selin Ak');
    app.fakeApi.reply(200, withNew());
    await tester.tapAndSettle(find.text(resendRow));
    expect(tester.recipients.first, ('Selin Ak', 'Bekliyor'));
  });

  testWidgets('istek sürerken form dokunmaya kapalıdır, pencere kapanmaz', (tester) async {
    await open(tester);
    await tester.fillInvite();
    final reply = app.fakeApi.hold();
    await tester.submit(sendInvite, settle: false);
    expect(tester.isBusy(sendInvite), isTrue);
    await tester.tap(find.widgetWithText(IconLink, _addPerson), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.sheetOpen, isTrue);
    expect(tester.personForms, hasLength(2));

    reply.reply(201, withNew());
    await tester.pumpAndSettle();
    expect(tester.sheetOpen, isFalse);
  });

  group('cevabı gelmeyen davet', () {
    /// Doldurulan davetin cevabını kaybeder.
    Future<void> loseReply(WidgetTester tester, {bool offline = true, String count = '1'}) async {
      await open(tester);
      await tester.fillInvite(count: count);
      offline ? app.fakeApi.offline() : app.fakeApi.reply(500);
      await tester.submit(sendInvite);
      expect(tester.sheetOpen, isTrue);
    }

    for (final offline in [true, false]) {
      testWidgets('${offline ? 'bağlantı' : 'sunucu'} hatasından sonra kayıtlıysa yeniden '
          'gönderilmez', (tester) async {
        await loseReply(tester, offline: offline);
        expect(find.text(offline ? _offline : 'Bir sorun oluştu. Yeniden dene.'), findsOneWidget);
        app.fakeApi.reply(
          200,
          withNew({
            'recipients': [selinJson('NOT_SENT'), canJson('NOT_SENT')],
          }),
        );
        await tester.submit(sendInvite);
        expect(app.fakeApi.sentRequests, [invitePath, staffPath]);
        expect(tester.sheetOpen, isFalse);
        expect(tester.invitations, hasLength(2));
        // E-postalar hâlâ gidiyor olabilir.
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('kaydedilmemişse yeniden gönderilir', (tester) async {
      await loseReply(tester);
      app.fakeApi.reply(200, before);
      app.fakeApi.reply(201, withNew());
      await tester.submit(sendInvite);
      expect(app.fakeApi.sentRequests, [invitePath, staffPath, invitePath]);
      expect(tester.sheetOpen, isFalse);
    });

    testWidgets('başka kişilere giden veya başka sayı arayan davet o davet değildir', (
      tester,
    ) async {
      await loseReply(tester);
      app.fakeApi.reply(
        200,
        staffJson(
          invitations: [
            invitationJson(9, {'wantedCount': 2}),
            invitationJson(8, {
              'recipients': [selinJson()],
            }),
            old,
          ],
        ),
      );
      app.fakeApi.reply(201, withNew());
      await tester.submit(sendInvite);
      expect(app.fakeApi.sentRequests, [invitePath, staffPath, invitePath]);
    });

    testWidgets('pencere açılmadan önce var olan aynı davet sayılmaz', (tester) async {
      app = await openStaff(tester, staffJson(invitations: [invitationJson(5)]));
      await tester.fillInvite();
      app.fakeApi.offline();
      await tester.submit(sendInvite);
      app.fakeApi.reply(200, staffJson(invitations: [invitationJson(5)]));
      app.fakeApi.reply(201, staffJson(invitations: [invitationJson(7), invitationJson(5)]));
      await tester.submit(sendInvite);
      expect(app.fakeApi.sentRequests, [invitePath, staffPath, invitePath]);
      expect(tester.invitations, hasLength(2));
    });

    testWidgets('liste de alınamazsa ikinci davet gönderilmez', (tester) async {
      await loseReply(tester);
      app.fakeApi.offline();
      await tester.submit(sendInvite);
      expect(app.fakeApi.sentRequests, [invitePath, staffPath]);
      expect(find.text(_offline), findsOneWidget);
    });

    testWidgets('pencere kapatılırsa liste yenilenir', (tester) async {
      await loseReply(tester);
      app.fakeApi.reply(200, withNew());
      await app.back(tester);
      expect(app.fakeApi.sentRequests, [invitePath, staffPath]);
      expect(tester.invitations, hasLength(2));
    });
  });
}
