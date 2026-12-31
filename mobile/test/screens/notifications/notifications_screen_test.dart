import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/app_badge.dart';
import 'package:sahabul/widgets/cards/app_card.dart';
import 'package:sahabul/widgets/cards/icon_box.dart';
import 'package:sahabul/widgets/notification/notification_card.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/main_header.dart';

import '../../support/business_json.dart';
import '../../support/fake_push.dart';
import '../../support/form_tester.dart';
import '../../support/notification_screen.dart';

void main() {
  Finder badge(int count) => find.widgetWithText(AppBadge, '$count');

  group('FR-57: liste', () {
    testWidgets('gün ve saat Türkiye saatiyle yazar', (tester) async {
      final app = await openNotifications(tester, [
        notificationJson(5),
        readJson(4, {'createdAt': '2026-12-26T21:00:00Z'}),
        readJson(3, {'createdAt': '2026-12-26T20:59:00Z'}),
        readJson(2, {'createdAt': '2026-12-25T12:00:00Z'}),
        readJson(1, {'createdAt': '2025-12-31T12:00:00Z'}),
      ]);

      expect(tester.days, ['Bugün', 'Dün', '25 Aralık', '31 Aralık 2025']);
      expect(tester.inCard(5, find.text('11:00')), findsOneWidget);
      expect(tester.inCard(4, find.text('00:00')), findsOneWidget);
      expect(tester.inCard(3, find.text('23:59')), findsOneWidget);
      final list = app.fakeApi.requests.firstWhere((request) => request.path == notificationsPath);
      expect(list.query, {'page': 0, 'size': 20});
    });

    testWidgets('aralıklar docs/05\'teki gibidir', (tester) async {
      await openNotifications(tester, [
        notificationJson(3),
        notificationJson(2),
        readJson(1, {'createdAt': '2026-12-26T12:00:00Z'}),
      ]);
      Rect rect(Finder finder) => tester.getRect(finder);
      final header = rect(find.byType(MainHeader));
      expect(rect(find.text('Bugün')).top - header.bottom, 16);
      expect(rect(tester.card(3)).top - rect(find.text('Bugün')).bottom, 8);
      expect(rect(tester.card(2)).top - rect(tester.card(3)).bottom, 8);
      expect(rect(find.text('Dün')).top - rect(tester.card(2)).bottom, 8 + 3);
      expect(rect(tester.card(1)).top - rect(find.text('Dün')).bottom, 8);
      expect((rect(tester.card(3)).left, rect(tester.card(3)).right), (18, 360 - 18));

      final box = rect(tester.inCard(3, find.byType(IconBox)));
      expect(box.size, const Size(34, 34));
      expect(box.topLeft - rect(tester.card(3)).topLeft, const Offset(12 + 1, 11 + 1));
      expect(rect(find.text('Bildirim 3')).left - box.right, 11);
    });

    testWidgets('sonraki sayfadan gelen kartta aynı günün başlığı yinelenmez', (tester) async {
      final app = await startNotifications(tester);
      app.fakeApi
        ..answerInOrder('GET', notificationsPath)
        ..reply(
          200,
          pageJson([for (var id = 40; id > 20; id--) readJson(id)], totalItems: 22, hasNext: true),
        )
        ..reply(
          200,
          pageJson(
            [
              readJson(20),
              readJson(19, {'createdAt': '2026-12-26T07:00:00Z'}),
            ],
            page: 1,
            totalItems: 22,
          ),
        );
      await app.go(tester, AppRoutes.notifications);
      expect(tester.days, ['Bugün']);

      await tester.scrollUntilVisible(tester.card(19), 300);
      await tester.pumpAndSettle();
      expect(tester.notificationIds, containsAllInOrder([21, 20, 19]));
      expect(tester.days, ['Dün']);
    });

    testWidgets('gece yarısından sonra öne gelince "Bugün" "Dün" olur', (tester) async {
      final app = await openNotifications(tester, [readJson(1)]);
      Countdown.now = () => DateTime.utc(2026, 12, 27, 21);
      await app.reopen(tester);
      expect(tester.days, ['Dün']);
    });

    testWidgets('14 türün simgesi docs/05\'teki gibidir', (tester) async {
      const icons = {
        'BOOKING_CONFIRMED': LucideIcons.check,
        'BOOKING_CANCELLED': LucideIcons.x,
        'REFUND_ISSUED': LucideIcons.banknote,
        'REVIEW_REPLIED': LucideIcons.messageCircle,
        'JOIN_REQUEST_RECEIVED': LucideIcons.userPlus,
        'PARTICIPANT_LEFT': LucideIcons.userMinus,
        'JOIN_REQUEST_ACCEPTED': LucideIcons.userCheck,
        'JOIN_REQUEST_REJECTED': LucideIcons.userX,
        'PARTICIPANT_REMOVED': LucideIcons.userMinus,
        'AD_CANCELLED': LucideIcons.x,
        'NEW_BOOKING': LucideIcons.calendar,
        'BOOKING_CANCELLED_FOR_BUSINESS': LucideIcons.x,
        'APPLICATION_DECIDED': LucideIcons.store,
        'NEW_REVIEW': LucideIcons.star,
      };
      await openNotifications(tester, [
        for (final (id, type) in icons.keys.indexed) readJson(id, {'type': type}),
      ], size: const Size(360, 2000));
      for (final (id, icon) in icons.values.indexed) {
        expect(tester.inCard(id, find.byIcon(icon)), findsOneWidget, reason: '$id');
      }
    });

    testWidgets('okunmamış kart zemini, kenarı, yazısı ve simgesiyle ayrılır', (tester) async {
      await openNotifications(tester, [notificationJson(2), readJson(1)]);
      final colors = tester.element(find.byType(NotificationCard).first).colors;
      for (final (id, background, border, weight, box, icon) in [
        (
          2,
          colors.unreadBackground,
          colors.unreadBorder,
          FontWeight.w700,
          colors.primary,
          colors.onPrimary,
        ),
        (1, colors.surface, colors.border, FontWeight.w600, colors.surfaceSecondary, colors.link),
      ]) {
        final material = tester.widget<Material>(
          find.descendant(
            of: tester.inCard(id, find.byType(AppCard)),
            matching: find.byType(Material),
          ),
        );
        expect(material.color, background);
        expect((material.shape! as RoundedRectangleBorder).side.color, border);
        expect(tester.widget<Text>(find.text('Bildirim $id')).style!.fontWeight, weight);
        final boxFinder = tester.inCard(id, find.byType(IconBox));
        final container = tester.widget<Container>(
          find.descendant(of: boxFinder, matching: find.byType(Container)),
        );
        expect((container.decoration! as BoxDecoration).color, box);
        expect(
          tester.widget<Icon>(find.descendant(of: boxFinder, matching: find.byType(Icon))).color,
          icon,
        );
      }
    });

    testWidgets('ekran okuyucu okunmamış kartı "Okunmamış" ile okur', (tester) async {
      await openNotifications(tester, [notificationJson(2), readJson(1)]);
      expect(tester.getSemantics(tester.card(2)).label, startsWith('Okunmamış\nBildirim 2'));
      expect(tester.getSemantics(tester.card(1)).label, startsWith('Bildirim 1'));
      expect(tester.getSemantics(find.text('Bugün')).label, 'Bugün');
    });
  });

  group('FR-64: durumlar', () {
    for (final (visitor, text) in const [
      (Visitor.player, 'Rezervasyon ve ilanlarındaki gelişmeler burada görünür.'),
      (Visitor.pendingOwner, 'Rezervasyonlardaki gelişmeler burada görünür.'),
      (Visitor.owner, 'Rezervasyonlardaki gelişmeler burada görünür.'),
      (Visitor.employee, 'Rezervasyonlardaki gelişmeler burada görünür.'),
    ]) {
      testWidgets('${visitor.name}: boş liste', (tester) async {
        // Sayı listeden önce artmış olabilir; boş listede bağlantı yine görünmez.
        await openNotifications(tester, [], unread: 1, visitor: visitor);
        final view = tester.widget<StatusView>(find.byType(StatusView));
        expect(
          (view.icon, view.title, view.text),
          (LucideIcons.bell, 'Henüz bildirimin yok', text),
        );
        expect(find.byType(MainHeader), findsOneWidget);
        expect(tester.showsReadAll, isFalse);
      });
    }

    testWidgets('yükleniyor, hata ve tanınmayan tür', (tester) async {
      final app = await startNotifications(tester);
      app.fakeApi.answerInOrder('GET', notificationsPath);
      final answer = app.fakeApi.hold();
      await app.go(tester, AppRoutes.notifications);
      expect(
        [for (final box in tester.widgetList<SkeletonBox>(find.byType(SkeletonBox))) box.height],
        [14, 74, 74, 14, 74, 74],
      );
      expect(find.byType(MainHeader), findsOneWidget);

      answer.reply(500);
      await tester.pumpAndSettle();
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      app.fakeApi.offline();
      await tester.submit('Yeniden dene');
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      app.fakeApi.reply(
        200,
        pageJson([
          notificationJson(1, {'type': 'YENI_TUR'}),
        ]),
      );
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      app.fakeApi.reply(200, pageJson([notificationJson(1)]));
      await tester.submit('Yeniden dene');
      expect(tester.notificationIds, [1]);
    });
  });

  group('FR-57: dokununca', () {
    testWidgets('yalnız o bildirim okunmuş olur, rozet azalır', (tester) async {
      final app = await openNotifications(tester, [notificationJson(2), notificationJson(1)]);
      final api = app.fakeApi;
      expect(api.requests.where((request) => request.method == 'POST'), isEmpty);
      expect(badge(2), findsOneWidget);

      api
        ..when('POST', readPath(2), 204)
        ..answerNotifications([readJson(2), notificationJson(1)]);
      await tester.openNotification(2);
      expect(app.location, AppRoutes.booking(40));
      await app.back(tester);
      expect(app.location, AppRoutes.notifications);
      expect(tester.unreadIds, {1});
      expect(badge(1), findsOneWidget);

      await tester.openNotification(2);
      expect(app.location, AppRoutes.booking(40));
      final posts = api.requests.where((request) => request.method == 'POST');
      expect(posts.map((request) => '$request'), ['POST ${readPath(2)}']);
    });

    testWidgets('kart ve rozet cevap beklenmeden değişir', (tester) async {
      final app = await openNotifications(tester, [notificationJson(2), notificationJson(1)]);
      final answer = app.fakeApi.hold();
      app.fakeApi.when('GET', unreadCountPath, 500);
      await tester.openNotification(2);
      await app.back(tester);
      expect(tester.unreadIds, {1});
      expect(badge(1), findsOneWidget);
      answer.reply(204);
      await tester.pumpAndSettle();
    });

    testWidgets('okunmuş isteği düşerse şerit çıkmaz, yenilenince okunmamış görünür', (
      tester,
    ) async {
      final app = await openNotifications(tester, [notificationJson(1)]);
      app.fakeApi
        ..when('POST', readPath(1), 500)
        ..when('GET', notificationsPath, 500)
        ..when('GET', unreadCountPath, 500);
      await tester.openNotification(1);
      await app.back(tester);
      expect(tester.unreadIds, isEmpty);
      expect(find.byType(AppBadge), findsNothing);
      expect(find.byType(SnackBar), findsNothing);

      app.fakeApi.answerNotifications([notificationJson(1)]);
      await app.reopen(tester);
      expect(tester.unreadIds, {1});
      expect(badge(1), findsOneWidget);
    });

    testWidgets('okunmuş isteği sürerken dönülürse liste onu bekler', (tester) async {
      final app = await openNotifications(tester, [notificationJson(2), notificationJson(1)]);
      final api = app.fakeApi;
      final answers = [api.hold(), api.hold()];
      int lists() => api.countOf('GET', notificationsPath);
      await tester.openNotification(2);
      await app.back(tester);
      await tester.openNotification(1);
      await app.back(tester);
      expect(lists(), 1);
      expect(tester.unreadIds, isEmpty);

      api.answerNotifications([readJson(2), readJson(1)]);
      answers[1].reply(204);
      await tester.pumpAndSettle();
      expect(lists(), 1);
      final counts = api.countOf('GET', unreadCountPath);
      answers[0].reply(204);
      await tester.pumpAndSettle();
      expect(lists(), greaterThan(1));
      expect(api.countOf('GET', unreadCountPath), counts + 1);
      expect(tester.unreadIds, isEmpty);
    });

    for (final (target, pitchId, visitor, address) in const [
      ('BOOKING', null, Visitor.employee, '/bookings/40'),
      ('AD', null, Visitor.player, '/ads/40'),
      ('REVIEW', 3, Visitor.player, '/pitches/3/reviews'),
      ('REVIEW', 3, Visitor.owner, '/pitches/3/reviews'),
      ('BUSINESS', null, Visitor.owner, '/account/business'),
      ('BUSINESS', null, Visitor.pendingOwner, '/business'),
    ]) {
      testWidgets('$target ${visitor.name} için $address açar', (tester) async {
        final app = await openNotifications(tester, [
          readJson(1, {'targetType': target, 'pitchId': pitchId}),
        ], visitor: visitor);
        await tester.openNotification(1);
        expect(app.location, address);
        if (address == visitor.home) {
          expect(app.canPop, isFalse);
        } else {
          await app.back(tester);
          expect(app.location, AppRoutes.notifications);
        }
      });
    }
  });

  group('FR-57: "Tümünü okundu say"', () {
    testWidgets('hatada şerit çıkar, başarılı olunca hepsi okunur', (tester) async {
      final app = await openNotifications(tester, [
        notificationJson(2),
        notificationJson(1),
      ], unread: 25);
      final api = app.fakeApi;
      api.when('POST', readAllPath, 500);
      await tester.readAll();
      expect(stripText('Bir sorun oluştu.'), findsOneWidget);
      expect(tester.unreadIds, {1, 2});
      expect(badge(25), findsOneWidget);

      api
        ..answerInOrder('POST', readAllPath)
        ..answerNotifications([readJson(3), readJson(2), readJson(1)]);
      api.answerUnread(25);
      final answer = api.hold();
      await tester.tap(stripText('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(api.countOf('POST', readAllPath), 2);
      await tester.readAll();
      expect(api.countOf('POST', readAllPath), 2);

      api.answerUnread(0);
      answer.reply(204);
      await tester.pumpAndSettle();
      expect(tester.notificationIds, [3, 2, 1]);
      expect(tester.unreadIds, isEmpty);
      expect(find.byType(AppBadge), findsNothing);
      expect(tester.showsReadAll, isFalse);
    });

    testWidgets('yenileme düşse de kartlar okunmuş, rozet sıfırdır', (tester) async {
      final app = await openNotifications(tester, [
        notificationJson(2),
        notificationJson(1),
      ], unread: 25);
      app.fakeApi
        ..when('POST', readAllPath, 204)
        ..when('GET', notificationsPath, 500)
        ..when('GET', unreadCountPath, 500);
      await tester.readAll();
      expect(tester.unreadIds, isEmpty);
      expect(app.badges.countOf(AppRoutes.notifications), 0);
      expect(tester.showsReadAll, isFalse);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('okunmamış yalnız yüklenmemiş sayfadaysa da görünür', (tester) async {
      final app = await openNotifications(tester, [readJson(1)]);
      expect(tester.showsReadAll, isFalse);
      app.fakeApi.answerUnread(3);
      await app.reopen(tester);
      expect(tester.showsReadAll, isTrue);
    });

    testWidgets('sayı listeden sonra gelince görünür', (tester) async {
      final app = await openNotifications(tester, [readJson(1)]);
      app.badges.setCount(AppRoutes.notifications, 3);
      await tester.pumpAndSettle();
      expect(tester.showsReadAll, isTrue);
    });

    testWidgets('sayı gelmediyse yüklü okunmamış kart yeter', (tester) async {
      final app = await startNotifications(tester);
      app.fakeApi
        ..answerNotifications([notificationJson(1)])
        ..when('GET', unreadCountPath, 500);
      await app.go(tester, AppRoutes.notifications);
      expect(find.byType(AppBadge), findsNothing);
      expect(tester.showsReadAll, isTrue);

      app.fakeApi.when('POST', readPath(1), 204);
      await tester.openNotification(1);
      expect(app.badges.countOf(AppRoutes.notifications), 0);
    });
  });

  group('yenileme:', () {
    testWidgets('ekrana dönünce ve uygulama öne gelince', (tester) async {
      final app = await openNotifications(tester, []);
      app.fakeApi.answerNotifications([readJson(1)]);
      await app.reopen(tester);
      expect(tester.notificationIds, [1]);

      await app.go(tester, AppRoutes.account);
      app.fakeApi.answerNotifications([readJson(2), readJson(1)]);
      await app.go(tester, AppRoutes.notifications);
      expect(tester.notificationIds, [2, 1]);
    });

    testWidgets('FR-57: açıkken gelen bildirim rozeti ve listeyi yeniler, şerit çıkmaz', (
      tester,
    ) async {
      final push = FakePush();
      final app = await openNotifications(tester, [notificationJson(1)], push: push);
      app.fakeApi.answerNotifications([notificationJson(2), notificationJson(1)]);
      push.arrive();
      await tester.pumpAndSettle();
      expect(tester.notificationIds, [2, 1]);
      expect(badge(2), findsOneWidget);
      expect(app.location, AppRoutes.notifications);

      await app.go(tester, AppRoutes.account);
      app.fakeApi.answerUnread(3);
      push.arrive();
      await tester.pumpAndSettle();
      expect(badge(3), findsOneWidget);
      expect(app.location, AppRoutes.account);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
