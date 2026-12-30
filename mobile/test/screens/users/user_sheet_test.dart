import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/cards/user_card.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/staff_screen.dart' show SentRequests;
import '../../support/users_screen.dart';

const _signedOut = 'Oturumu hemen kapanır ve giriş yapamaz.';
const _restored = 'Yeniden açınca hesap askıdan önceki durumuna döner.';
const _offline = 'Bağlantı kurulamadı. Yeniden dene.';
const _serverError = 'Bir sorun oluştu. Yeniden dene.';

/// docs/05 Ekran 23'teki tablo: kullanıcı, askıya alma onayı, bilgi kutusu.
const _effects = [
  (
    'oyuncu',
    {'role': 'PLAYER'},
    '$_signedOut Açık ilanı kapanır, cevaplanmamış istekleri düşer. Rezervasyonları ve kabul '
        'edildiği maçlar geçerli kalır.',
    '$_restored Kapanan ilanı yeniden açılmaz.',
  ),
  (
    'onaylı sahip',
    {'role': 'OWNER', 'businessApproved': true},
    '$_signedOut Sahaları oyunculara görünmez, yeni rezervasyon alınmaz. Yapılmış '
        'rezervasyonlar geçerli kalır; çalışanları yalnız takvimi görür ve rezervasyon iptal '
        'eder.',
    '$_restored İşletmesi eski hâline döner.',
  ),
  ('onaysız sahip', {'role': 'OWNER'}, _signedOut, _restored),
  ('çalışan', {'role': 'EMPLOYEE'}, _signedOut, _restored),
];

void main() {
  /// Sürerken kapanmayan pencereyi iki yolla kapatmayı dener.
  Future<void> expectStaysOpen(WidgetTester tester, String title) async {
    Future<void> closingAnimation() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.binding.handlePopRoute();
    await closingAnimation();
    expect(tester.inSheet(title), findsOneWidget);
    await tester.tapAt(const Offset(180, 20));
    await closingAnimation();
    expect(tester.inSheet(title), findsOneWidget);
  }

  group('FR-61: kullanıcı penceresi', () {
    testWidgets('açık hesapta e-posta, etiketler ve tehlikeli satır vardır', (tester) async {
      final app = await openUsers(tester, [
        userJson(1),
        userJson(2, {'status': 'UNVERIFIED'}),
        userJson(3, {'status': 'PASSIVE'}),
      ]);
      for (final (name, tag) in [
        ('Kişi 1', 'Aktif'),
        ('Kişi 2', 'Doğrulanmamış'),
        ('Kişi 3', 'Pasif'),
      ]) {
        await tester.openUser(name);
        expect(tester.inSheet(name), findsOneWidget);
        expect(tester.tagsIn(tester.sheet), ['Oyuncu', tag]);
        expect(tester.toneIn(tester.sheet), StatusTone.neutral);
        final row = tester.widget<AppRow>(find.byType(AppRow));
        expect(
          (row.icon, row.text, row.kind),
          (LucideIcons.lock, suspendButton, AppRowKind.danger),
        );
        expect(find.byType(InfoBox), findsNothing);
        expect(find.byType(PrimaryButton), findsNothing);
        await app.back(tester);
      }
      expect(app.fakeApi.sentRequests, isEmpty);
    });

    testWidgets('aralıklar docs/05\'teki gibidir', (tester) async {
      final app = await openUsers(tester, [userJson(1), suspendedJson(2)]);
      Rect inSheet(Finder finder) =>
          tester.getRect(find.descendant(of: tester.sheet, matching: finder));

      await tester.openUser('Kişi 1');
      final tags = inSheet(find.byType(UserTags));
      expect(tags.top - inSheet(find.text('kisi1@example.com')).bottom, 8);
      expect(inSheet(find.byType(AppRow)).top - tags.bottom, 8);
      await app.back(tester);

      await tester.openUser('Kişi 2');
      expect(inSheet(find.byType(InfoBox)).top - inSheet(find.byType(UserTags)).bottom, 12);
    });

    testWidgets('askı günü Türkiye saatiyledir, geçen yılda yıl da yazar', (tester) async {
      final app = await openUsers(tester, [
        suspendedJson(1, {'suspendedAt': '2026-12-24T21:30:00Z'}),
        suspendedJson(2, {'suspendedAt': '2025-12-20T09:00:00Z', 'status': 'PASSIVE'}),
      ]);
      await tester.openUser('Kişi 1');
      expect(tester.inSheet("kisi1@example.com · 25 Aralık'ta askıya alındı"), findsOneWidget);
      expect(tester.tagsIn(tester.sheet), ['Oyuncu', 'Askıda']);
      expect(tester.toneIn(tester.sheet), StatusTone.negative);
      expect(find.byType(AppRow), findsNothing);
      await app.back(tester);
      await tester.openUser('Kişi 2');
      expect(tester.inSheet("kisi2@example.com · 20 Aralık 2025'te askıya alındı"), findsOneWidget);
      expect(tester.tagsIn(tester.sheet), ['Oyuncu', 'Askıda']);
    });

    for (final (name, changes, suspendText, infoText) in _effects) {
      testWidgets('$name için etkiler docs/05\'teki gibidir', (tester) async {
        final app = await openUsers(tester, [userJson(1, changes), suspendedJson(2, changes)]);
        await tester.openSuspend('Kişi 1');
        expect(tester.inSheet('Kişi 1 askıya alınsın mı?'), findsOneWidget);
        expect(tester.inSheet(suspendText), findsOneWidget);
        expect(tester.widget<PrimaryButton>(tester.button(suspendButton)).danger, isTrue);
        await app.back(tester);
        await tester.openUser('Kişi 2');
        expect(tester.infoText, infoText);
        expect(tester.widget<PrimaryButton>(tester.button(reactivateButton)).danger, isFalse);
      });
    }
  });

  group('FR-61: askıya alma', () {
    testWidgets('onaylanmadan istek gitmez, üç yolla da şeritsiz kapanır', (tester) async {
      final app = await openUsers(tester, [userJson(1)]);
      for (final close in [
        () => tester.tap(find.text('Vazgeç')),
        () => tester.tapAt(const Offset(180, 20)),
        () => app.back(tester),
      ]) {
        await tester.openSuspend('Kişi 1');
        await close();
        await tester.pumpAndSettle();
        expect(tester.sheetOpen, isFalse);
      }
      expect(app.fakeApi.sentRequests, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('kart yerinde değişir, liste yeniden istenmez', (tester) async {
      final app = await openUsers(tester, [userJson(1), userJson(2), userJson(3)]);
      await tester.openSuspend('Kişi 2');
      app.fakeApi.reply(200, suspendedJson(2));
      await tester.submit(suspendButton);
      expect(app.fakeApi.sentRequests, [suspendPath(2)]);
      expect(tester.sheetOpen, isFalse);
      expect(stripText('Kişi 2 askıya alındı.'), findsOneWidget);
      expect(tester.userNames, ['Kişi 1', 'Kişi 2', 'Kişi 3']);
      expect(tester.tagsIn(tester.userCard('Kişi 2')), ['Oyuncu', 'Askıda']);
      expect(tester.tagsIn(tester.userCard('Kişi 1')), ['Oyuncu']);
    });

    testWidgets('cevaptaki ad, rol ve tarih gösterilir', (tester) async {
      final app = await openUsers(tester, [userJson(1)]);
      await tester.openSuspend('Kişi 1');
      app.fakeApi.reply(
        200,
        suspendedJson(1, {
          'fullName': 'Yeni Ad',
          'role': 'OWNER',
          'businessApproved': true,
          'suspendedAt': '2026-12-22T09:00:00Z',
        }),
      );
      await tester.submit(suspendButton);
      expect(stripText('Yeni Ad askıya alındı.'), findsOneWidget);
      expect(tester.tagsIn(tester.userCard('Yeni Ad')), ['İşletme sahibi', 'Askıda']);

      await tester.openUser('Yeni Ad');
      expect(tester.inSheet("kisi1@example.com · 22 Aralık'ta askıya alındı"), findsOneWidget);
      expect(tester.infoText, endsWith('İşletmesi eski hâline döner.'));
    });

    testWidgets('hatalar düğmenin üstünde yazar; kapatılınca liste yenilenir', (tester) async {
      final app = await openUsers(tester, [userJson(1)]);
      await tester.openSuspend('Kişi 1');
      app.fakeApi.offline();
      await tester.submit(suspendButton);
      expect(tester.inSheet(_offline), findsOneWidget);
      expect(
        tester.getRect(tester.inSheet(_offline)).bottom,
        lessThan(tester.getRect(tester.button(suspendButton)).top),
      );
      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.submit(suspendButton);
      expect(tester.inSheet(_serverError), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson([suspendedJson(1)]));
      await app.back(tester);
      expect(app.fakeApi.requests.single.path, '/api/admin/users');
      expect(tester.tagsIn(tester.userCard('Kişi 1')), ['Oyuncu', 'Askıda']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('hatadan sonra başarılı olursa liste yenilenmez', (tester) async {
      final app = await openUsers(tester, [userJson(1)]);
      await tester.openSuspend('Kişi 1');
      app.fakeApi
        ..offline()
        ..reply(200, suspendedJson(1));
      await tester.submit(suspendButton);
      await tester.submit(suspendButton);
      expect(app.fakeApi.sentRequests, [suspendPath(1), suspendPath(1)]);
      expect(stripText('Kişi 1 askıya alındı.'), findsOneWidget);
    });

    testWidgets('istek sürerken pencere kapanmaz, ikinci istek gitmez', (tester) async {
      final app = await openUsers(tester, [userJson(1)]);
      await tester.openSuspend('Kişi 1');
      final held = app.fakeApi.hold();
      await tester.startAction(suspendButton);
      expect(tester.isBusy(suspendButton), isTrue);
      await tester.tap(tester.button(suspendButton), warnIfMissed: false);
      await tester.tap(find.text('Vazgeç'), warnIfMissed: false);
      await expectStaysOpen(tester, 'Kişi 1 askıya alınsın mı?');
      expect(app.fakeApi.sentRequests, [suspendPath(1)]);
      held.reply(200, suspendedJson(1));
      await tester.pumpAndSettle();
      expect(tester.sheetOpen, isFalse);
    });

    testWidgets('oturum düştüyse pencere kapanır, Giriş açılır', (tester) async {
      final app = await openUsers(tester, [userJson(1)]);
      await tester.openSuspend('Kişi 1');
      // İkincisi, pencere kapanınca istenen listenindir.
      app.fakeApi
        ..error('UNAUTHENTICATED', status: 401)
        ..error('UNAUTHENTICATED', status: 401);
      await tester.submit(suspendButton);
      expect(app.location, AppRoutes.login);
      expect(tester.sheetOpen, isFalse);
    });
  });

  group('FR-71: yeniden açma', () {
    testWidgets('önceki durumuna döner; kart yerinde değişir, onay istenmez', (tester) async {
      final app = await openUsers(tester, [
        userJson(1),
        suspendedJson(2, {'status': 'PASSIVE'}),
      ]);
      await tester.openUser('Kişi 2');
      app.fakeApi.reply(200, userJson(2, {'fullName': 'Yeni Ad', 'status': 'PASSIVE'}));
      await tester.submit(reactivateButton);
      expect(app.fakeApi.sentRequests, [reactivatePath(2)]);
      expect(tester.sheetOpen, isFalse);
      expect(stripText('Yeni Ad yeniden açıldı.'), findsOneWidget);
      expect(tester.userNames, ['Kişi 1', 'Yeni Ad']);
      expect(tester.tagsIn(tester.userCard('Yeni Ad')), ['Oyuncu', 'Pasif']);
    });

    testWidgets('hatalar düğmenin üstünde yazar; kapatılınca liste yenilenir', (tester) async {
      final app = await openUsers(tester, [suspendedJson(1)]);
      await tester.openUser('Kişi 1');
      app.fakeApi.offline();
      await tester.submit(reactivateButton);
      expect(tester.inSheet(_offline), findsOneWidget);
      app.fakeApi.error('NOT_FOUND', status: 404);
      await tester.submit(reactivateButton);
      expect(tester.inSheet(_serverError), findsOneWidget);
      expect(
        tester.getRect(tester.inSheet(_serverError)).bottom,
        lessThan(tester.getRect(tester.button(reactivateButton)).top),
      );
      expect(find.byType(SnackBar), findsNothing);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson([userJson(1)]));
      await app.back(tester);
      expect(app.fakeApi.requests.single.path, '/api/admin/users');
      expect(tester.tagsIn(tester.userCard('Kişi 1')), ['Oyuncu']);
    });

    testWidgets('hatadan sonra başarılı olursa liste yenilenmez', (tester) async {
      final app = await openUsers(tester, [suspendedJson(1)]);
      await tester.openUser('Kişi 1');
      app.fakeApi
        ..offline()
        ..reply(200, userJson(1));
      await tester.submit(reactivateButton);
      await tester.submit(reactivateButton);
      expect(app.fakeApi.sentRequests, [reactivatePath(1), reactivatePath(1)]);
    });

    testWidgets('istek sürerken pencere kapanmaz, ikinci istek gitmez', (tester) async {
      final app = await openUsers(tester, [suspendedJson(1)]);
      await tester.openUser('Kişi 1');
      final held = app.fakeApi.hold();
      await tester.startAction(reactivateButton);
      expect(tester.isBusy(reactivateButton), isTrue);
      await tester.tap(tester.button(reactivateButton), warnIfMissed: false);
      await expectStaysOpen(tester, 'Kişi 1');
      expect(app.fakeApi.sentRequests, [reactivatePath(1)]);
      held.reply(200, userJson(1));
      await tester.pumpAndSettle();
      expect(tester.sheetOpen, isFalse);
    });

    testWidgets('oturum düştüyse pencere kapanır, Giriş açılır', (tester) async {
      final app = await openUsers(tester, [suspendedJson(1)]);
      await tester.openUser('Kişi 1');
      app.fakeApi
        ..error('UNAUTHENTICATED', status: 401)
        ..error('UNAUTHENTICATED', status: 401);
      await tester.submit(reactivateButton);
      expect(app.location, AppRoutes.login);
      expect(tester.sheetOpen, isFalse);
    });
  });
}
