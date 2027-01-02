import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/bars/bottom_bar.dart';
import 'package:sahabul/widgets/buttons/icon_tap.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/invitation_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../../support/ad_screens.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';
import '../../support/staff_json.dart';
import '../../support/staff_screen.dart';
import '../../support/test_app.dart';

const _changed = 'Davetin durumu değişti.';
const _offline = 'Bağlantı kurulamadı.';
const _offlineInSheet = 'Bağlantı kurulamadı. Yeniden dene.';
const _cancelTitle = "Selin Ak'ın daveti iptal edilsin mi?";
const _removeTitle = 'Ahmet Demir çıkarılsın mı?';

final _staff = staffJson(
  employees: [
    employeeJson(3),
    employeeJson(4, name: 'Ece Kaya', email: 'ece@example.com', startedAt: '2025-12-31T22:00:00Z'),
  ],
  invitations: [invitationJson(7)],
);

/// Selin'in durumu [status] olan davet.
Map<String, dynamic> _withSelin(String status) => staffJson(
  employees: [employeeJson(3)],
  invitations: [
    invitationJson(7, {
      'recipients': [selinJson(status), canJson()],
    }),
  ],
);

void main() {
  group('liste', () {
    testWidgets('FR-14: çalışanlar adı, e-postası ve başlangıcıyla görünür', (tester) async {
      final app = await startStaff(tester);
      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, _staff);
      await app.push(tester, AppRoutes.employees);

      expect(app.fakeApi.sentRequests, [staffPath]);
      expect(tester.sections, ['Çalışanlar (2)', 'Davetler']);
      expect(tester.people, [
        ('Ahmet Demir', 'ahmet@example.com'),
        ('Ece Kaya', 'ece@example.com'),
      ]);
      // Başlangıç Türkiye saatiyle 1 Ocak'tır.
      expect(tester.notes, ["10 Eylül'den beri", "1 Ocak'tan beri"]);
      expect(find.widgetWithText(BottomBar, openInvite), findsOneWidget);
    });

    testWidgets('FR-13: davetin üç durumu kabul edeni, bitişi ve etiketiyle yazar', (tester) async {
      await openStaff(
        tester,
        staffJson(
          employees: [employeeJson(3)],
          invitations: [
            invitationJson(9, {'wantedCount': 2, 'acceptedCount': 1}),
            invitationJson(8, {'expiresAt': '2027-01-02T21:30:00Z'}),
            invitationJson(7, {'status': 'FULL', 'acceptedCount': 1}),
            invitationJson(6, {'status': 'EXPIRED', 'expiresAt': '2026-09-17T10:00:00Z'}),
          ],
        ),
      );
      expect(tester.invitations, [
        ('2 çalışan aranıyor', "1 kişi kabul etti · 29 Aralık'a kadar", 'Açık'),
        ('1 çalışan aranıyor', "Kimse kabul etmedi · 3 Ocak 2027'ye kadar", 'Açık'),
        ('1 çalışan aranıyor', '1 kişi kabul etti', 'Doldu'),
        ('1 çalışan aranıyor', "Kimse kabul etmedi · 17 Eylül'de bitti", 'Süresi doldu'),
      ]);
      expect(
        [
          for (final card in tester.widgetList<InvitationCard>(find.byType(InvitationCard)))
            card.tag.tone,
        ],
        [StatusTone.positive, StatusTone.positive, StatusTone.neutral, StatusTone.neutral],
      );
    });

    testWidgets('FR-13: yalnız bekleyen, kodu gitmeyen ve kilitlenen kişiye dokunulur', (
      tester,
    ) async {
      const statuses = {
        'WAITING': ('Bekliyor', StatusTone.neutral, true),
        'NOT_SENT': ('Kod gitmedi', StatusTone.negative, true),
        'LOCKED': ('Kod kilitlendi', StatusTone.negative, true),
        'ACCEPTED': ('Kabul etti', StatusTone.positive, false),
        'CANCELLED': ('İptal ettin', StatusTone.neutral, false),
        'EXPIRED': ('Süresi doldu', StatusTone.neutral, false),
        'FULL': ('Geçersiz', StatusTone.neutral, false),
      };
      await openStaff(
        tester,
        staffJson(
          invitations: [
            invitationJson(7, {
              'recipients': [
                for (final (index, status) in statuses.keys.indexed)
                  recipientJson(index, status, '$status@example.com', status),
              ],
            }),
          ],
        ),
      );
      final card = tester.widget<InvitationCard>(find.byType(InvitationCard));
      expect([
        for (final person in card.people) (person.tag.text, person.tag.tone, person.onTap != null),
      ], statuses.values);
      expect(find.byIcon(LucideIcons.chevronRight), findsNWidgets(3));

      await tester.openPerson('LOCKED');
      expect(find.text("LOCKED@example.com · Kod kilitlendi · 29 Aralık'a kadar"), findsOneWidget);
      expect(tester.rows, [resendRow, cancelInvitation]);
      expect(
        tester.widget<AppRow>(find.widgetWithText(AppRow, resendRow)).kind,
        AppRowKind.noArrow,
      );
      expect(
        tester.widget<AppRow>(find.widgetWithText(AppRow, cancelInvitation)).kind,
        AppRowKind.danger,
      );
    });

    testWidgets('çalışan yokken başlıkta sayı yoktur, not görünür', (tester) async {
      await openStaff(tester, staffJson(invitations: [invitationJson(7)]));
      expect(tester.sections, ['Çalışanlar', 'Davetler']);
      expect(tester.notes, ['Henüz kabul eden yok.']);
      expect(tester.people, isEmpty);
    });

    testWidgets('davet yokken "Davetler" başlığı yoktur', (tester) async {
      await openStaff(tester, staffJson(employees: [employeeJson(3)]));
      expect(tester.sections, ['Çalışanlar (1)']);
    });

    testWidgets('FR-64: boş durumda alt çubuk yerindedir', (tester) async {
      await openStaff(tester, staffJson());
      final view = tester.widget<StatusView>(find.byType(StatusView));
      expect(
        (view.icon, view.title, view.text, view.button),
        (
          LucideIcons.users,
          'Henüz çalışanın yok',
          'Davet ettiğin kişiler kabul edince takvimi seninle birlikte yönetir.',
          null,
        ),
      );
      expect(find.widgetWithText(BottomBar, openInvite), findsOneWidget);
    });

    testWidgets('FR-64: yüklenirken iskelet durur, alt çubuk yoktur', (tester) async {
      final app = await startStaff(tester);
      final reply = app.fakeApi.hold();
      app.router.router.push(AppRoutes.employees);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(
        [
          for (final box in tester.widgetList<SkeletonBox>(find.byType(SkeletonBox)))
            (box.width, box.height, box.radius),
        ],
        [
          (double.infinity, 64, 14),
          (double.infinity, 64, 14),
          (110, 22, 6),
          (double.infinity, 230, 14),
        ],
      );
      expect(find.text('Çalışanlar'), findsOneWidget);
      expect(find.byType(BottomBar), findsNothing);
      reply.reply(200, _staff);
      await tester.pumpAndSettle();
      expect(find.byType(BottomBar), findsOneWidget);
    });

    testWidgets('FR-64: bağlantı ve sunucu hatasında alt çubuk yoktur, yeniden denenir', (
      tester,
    ) async {
      final app = await startStaff(tester);
      app.fakeApi.offline();
      await app.push(tester, AppRoutes.employees);
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      expect(find.byType(BottomBar), findsNothing);

      app.fakeApi.reply(500);
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      expect(find.byType(BottomBar), findsNothing);

      app.fakeApi.reply(200, _staff);
      await tester.submit('Yeniden dene');
      expect(tester.people, hasLength(2));
    });

    testWidgets('ekrana dönünce liste arkada yenilenir', (tester) async {
      final app = await openStaff(tester, _staff);
      app.fakeApi.reply(200, staffJson(employees: [employeeJson(3)]));
      await app.push(tester, '/pitches/4/reviews');
      await app.back(tester);
      expect(app.fakeApi.sentRequests, [staffPath]);
      expect(tester.sections, ['Çalışanlar (1)']);
    });
  });

  group('yeni kod', () {
    testWidgets('FR-13: gidince pencere kapanır, şerit çıkar', (tester) async {
      final app = await openStaff(tester, _withSelin('LOCKED'));
      await tester.openPerson('Selin Ak');
      app.fakeApi.reply(200, _withSelin('WAITING'));
      await tester.tapRow(resendRow);

      expect(app.fakeApi.sentRequests, [resendPath]);
      expect(tester.sheetOpen, isFalse);
      expect(stripText('Yeni kod gönderildi.'), findsOneWidget);
      expect(tester.recipients.first, ('Selin Ak', 'Bekliyor'));
    });

    testWidgets('sürerken satırda işaret döner, pencere kapanmaz', (tester) async {
      final app = await openStaff(tester, _staff);
      await tester.openPerson('Selin Ak');
      final reply = app.fakeApi.hold();
      await tester.tap(find.text(resendRow));
      await tester.pump();
      expect(tester.widget<AppRow>(find.widgetWithText(AppRow, resendRow)).busy, isTrue);

      await tester.tap(find.text(resendRow));
      await tester.tap(find.text(cancelInvitation));
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.sheetOpen, isTrue);
      expect(find.text(_cancelTitle), findsNothing);
      expect(app.fakeApi.requests, hasLength(1));

      reply.reply(200, _staff);
      await tester.pumpAndSettle();
      expect(tester.sheetOpen, isFalse);
    });

    testWidgets('e-posta gitmezse şerit çıkar, liste yenilenir, "Yeniden dene" gönderir', (
      tester,
    ) async {
      final app = await openStaff(tester, _staff);
      await tester.openPerson('Selin Ak');
      app.fakeApi.error('EMAIL_NOT_SENT');
      app.fakeApi.reply(200, _withSelin('NOT_SENT'));
      await tester.tapRow(resendRow);

      expect(app.fakeApi.sentRequests, [resendPath, staffPath]);
      expect(tester.sheetOpen, isFalse);
      expect(stripText('Kod gönderilemedi.'), findsOneWidget);
      expect(tester.recipients.first, ('Selin Ak', 'Kod gitmedi'));

      app.fakeApi.reply(200, _withSelin('WAITING'));
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.sentRequests, [resendPath, staffPath, resendPath]);
      expect(stripText('Yeni kod gönderildi.'), findsOneWidget);
      expect(tester.recipients.first, ('Selin Ak', 'Bekliyor'));
    });

    testWidgets('bağlantı ve sunucu hatasında genel şerit çıkar, liste yenilenir', (tester) async {
      final app = await openStaff(tester, _staff);
      for (final (fail, text) in [
        (app.fakeApi.offline, _offline),
        (() => app.fakeApi.reply(500), 'Bir sorun oluştu.'),
      ]) {
        app.fakeApi.requests.clear();
        await tester.openPerson('Selin Ak');
        fail();
        app.fakeApi.reply(200, _withSelin('NOT_SENT'));
        await tester.tapRow(resendRow);
        expect(app.fakeApi.sentRequests, [resendPath, staffPath]);
        expect(tester.sheetOpen, isFalse);
        expect(stripText(text), findsOneWidget);
        expect(tester.recipients.first, ('Selin Ak', 'Kod gitmedi'));
      }
    });

    testWidgets('davet bu sırada kabul edildiyse liste yenilenir', (tester) async {
      final app = await openStaff(tester, _staff);
      await tester.openPerson('Selin Ak');
      app.fakeApi.error('INVITATION_CHANGED', status: 409);
      app.fakeApi.reply(200, _withSelin('ACCEPTED'));
      await tester.tapRow(resendRow);

      expect(app.fakeApi.sentRequests, [resendPath, staffPath]);
      expect(tester.sheetOpen, isFalse);
      expect(stripText(_changed), findsOneWidget);
      expect(tester.recipients.first, ('Selin Ak', 'Kabul etti'));
    });

    testWidgets('oturum düştüyse yalnız Giriş açılır', (tester) async {
      final app = await openStaff(tester, _staff);
      await tester.openPerson('Selin Ak');
      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      await tester.tapRow(resendRow);
      expect(app.location, AppRoutes.login);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('daveti iptal', () {
    Future<TestApp> openCancel(WidgetTester tester) async {
      final app = await openStaff(tester, _staff);
      await tester.openPerson('Selin Ak');
      await tester.tapRow(cancelInvitation);
      return app;
    }

    testWidgets('FR-13: onaylanmadan istek gitmez', (tester) async {
      final app = await openCancel(tester);
      expect(find.text(_cancelTitle), findsOneWidget);
      expect(
        find.text(
          'Kodu geçersiz olur. Diğer kişilerin daveti sürer, aradığın çalışan sayısı değişmez.',
        ),
        findsOneWidget,
      );
      expect(find.text(resendRow), findsNothing);
      await tester.tapText('Vazgeç');
      expect(tester.sheetOpen, isFalse);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('FR-13: onaylanınca yalnız o kişi iptal olur', (tester) async {
      final app = await openCancel(tester);
      app.fakeApi.reply(200, _withSelin('CANCELLED'));
      await tester.submit(cancelInvitation);
      expect(app.fakeApi.sentRequests, [cancelInvitationPath]);
      expect(tester.sheetOpen, isFalse);
      expect(tester.recipients, [('Selin Ak', 'İptal ettin'), ('Can Su', 'Bekliyor')]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('davet bu sırada kabul edildiyse pencere kapanır, liste yenilenir', (tester) async {
      final app = await openCancel(tester);
      app.fakeApi.error('INVITATION_CHANGED', status: 409);
      app.fakeApi.reply(200, _withSelin('ACCEPTED'));
      await tester.submit(cancelInvitation);
      expect(app.fakeApi.sentRequests, [cancelInvitationPath, staffPath]);
      expect(tester.sheetOpen, isFalse);
      expect(stripText(_changed), findsOneWidget);
      expect(tester.recipients.first, ('Selin Ak', 'Kabul etti'));
    });

    testWidgets('hata pencerede yazar; "Vazgeç" listeyi yeniler', (tester) async {
      final app = await openCancel(tester);
      app.fakeApi.offline();
      await tester.submit(cancelInvitation);
      expect(find.text(_offlineInSheet), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(app.fakeApi.sentRequests, [cancelInvitationPath]);

      app.fakeApi.reply(200, _withSelin('CANCELLED'));
      await tester.tapText('Vazgeç');
      expect(app.fakeApi.sentRequests, [cancelInvitationPath, staffPath]);
      expect(tester.recipients.first, ('Selin Ak', 'İptal ettin'));
    });

    testWidgets('istek sürerken pencere kapanmaz', (tester) async {
      final app = await openCancel(tester);
      final reply = app.fakeApi.hold();
      await tester.submit(cancelInvitation, settle: false);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(_cancelTitle), findsOneWidget);
      expect(app.fakeApi.sentRequests, [cancelInvitationPath]);

      reply.reply(200, _withSelin('CANCELLED'));
      await tester.pumpAndSettle();
      expect(tester.sheetOpen, isFalse);
      expect(tester.recipients.first, ('Selin Ak', 'İptal ettin'));
    });

    testWidgets('hatadan sonra yeniden denenen iptal listeyi ayrıca istemez', (tester) async {
      final app = await openCancel(tester);
      app.fakeApi.offline();
      await tester.submit(cancelInvitation);
      app.fakeApi.reply(200, _withSelin('CANCELLED'));
      await tester.submit(cancelInvitation);
      expect(app.fakeApi.sentRequests, [cancelInvitationPath, cancelInvitationPath]);
    });
  });

  group('çalışan çıkarma', () {
    Finder removeIcon(String name) =>
        find.byWidgetPredicate((widget) => widget is IconTap && widget.label == '$name çıkar');

    testWidgets('FR-14: onaylanınca çalışan listeden kalkar', (tester) async {
      final app = await openStaff(tester, _staff);
      await tester.tapAndSettle(removeIcon('Ahmet Demir'));
      expect(find.text(_removeTitle), findsOneWidget);
      expect(
        find.text(
          'İşletmene erişimi hemen kesilir. Yaptığı işlemlerin kayıtları kalır. Yerine birini '
          'almak için yeni davet açmalısın.',
        ),
        findsOneWidget,
      );
      await tester.tapText('Vazgeç');
      expect(app.fakeApi.requests, isEmpty);

      await tester.tapAndSettle(removeIcon('Ahmet Demir'));
      app.fakeApi.reply(
        200,
        staffJson(
          employees: [employeeJson(4, name: 'Ece Kaya', email: 'ece@example.com')],
        ),
      );
      await tester.submit('Çıkar');
      expect(app.fakeApi.sentRequests, [removePath]);
      expect(tester.people, [('Ece Kaya', 'ece@example.com')]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('son çalışan çıkınca daveti listede kalır', (tester) async {
      final app = await openStaff(tester, _withSelin('ACCEPTED'));
      await tester.tapAndSettle(removeIcon('Ahmet Demir'));
      app.fakeApi.reply(
        200,
        staffJson(
          invitations: [
            invitationJson(7, {
              'recipients': [selinJson('ACCEPTED')],
            }),
          ],
        ),
      );
      await tester.submit('Çıkar');
      expect(tester.notes, ['Henüz kabul eden yok.']);
      expect(tester.recipients, [('Selin Ak', 'Kabul etti')]);
    });

    testWidgets('hata pencerede yazar; istek sürerken pencere kapanmaz', (tester) async {
      final app = await openStaff(tester, _staff);
      await tester.tapAndSettle(removeIcon('Ahmet Demir'));
      final reply = app.fakeApi.hold();
      await tester.submit('Çıkar', settle: false);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(20, 20));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(_removeTitle), findsOneWidget);

      reply.offline();
      await tester.pumpAndSettle();
      expect(find.text(_offlineInSheet), findsOneWidget);
      app.fakeApi.reply(200, staffJson(employees: [employeeJson(3)]));
      await app.back(tester);
      expect(app.fakeApi.sentRequests, [removePath, staffPath]);
      expect(tester.sections, ['Çalışanlar (1)']);
    });
  });
}
