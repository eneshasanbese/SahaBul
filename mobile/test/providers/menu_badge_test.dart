import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/widgets/app_badge.dart';

import '../support/complaint_screens.dart' show businessesCountPath, complaintsCountPath;
import '../support/fake_api.dart';
import '../support/notification_screen.dart';
import '../support/screen.dart';
import '../support/staff_screen.dart' show SentRequests;
import '../support/test_app.dart';

void main() {
  late TestApp app;

  void answer(int count) => app.fakeApi.when('GET', businessesCountPath, 200, {'count': count});

  void answerComplaints(int count) =>
      app.fakeApi.when('GET', complaintsCountPath, 200, {'count': count});

  Future<void> open(WidgetTester tester, {int count = 3, int complaints = 0}) async {
    setScreen(tester, const Size(360, 640));
    app = TestApp(badges: badgeSources);
    answer(count);
    answerComplaints(complaints);
    await app.pump(tester);
    await app.logIn(tester, Visitor.admin);
  }

  testWidgets('FR-75: yönetici girince bekleyen başvuru sayısını İşletmeler\'de görür', (
    tester,
  ) async {
    await open(tester);
    expect(app.fakeApi.sentRequests, ['GET $businessesCountPath', 'GET $complaintsCountPath']);
    expect(find.descendant(of: find.byType(AppBadge), matching: find.text('3')), findsOneWidget);
    final button = tester.getRect(find.widgetWithText(InkWell, 'İşletmeler').last);
    expect(button.contains(tester.getCenter(find.byType(AppBadge))), isTrue);
  });

  testWidgets('FR-75: bekleyen şikâyet sayısı Şikâyetler\'de görünür, 0 olunca kalkar', (
    tester,
  ) async {
    await open(tester, count: 0, complaints: 12);
    final badge = find.byType(AppBadge);
    expect(find.descendant(of: badge, matching: find.text('12')), findsOneWidget);
    final button = tester.getRect(find.widgetWithText(InkWell, 'Şikâyetler').last);
    expect(button.contains(tester.getCenter(badge)), isTrue);

    answerComplaints(0);
    await app.reopen(tester);
    expect(badge, findsNothing);
  });

  testWidgets('FR-75: sayı 0 ise rozet yoktur', (tester) async {
    await open(tester, count: 0);
    expect(find.byType(AppBadge), findsNothing);
  });

  group('sayı yenilenir:', () {
    testWidgets('uygulama öne gelince', (tester) async {
      await open(tester);
      answer(5);
      await app.reopen(tester);
      expect(find.widgetWithText(AppBadge, '5'), findsOneWidget);
    });

    testWidgets('alt menüyle ekran değişince', (tester) async {
      await open(tester);
      answer(4);
      await tester.tap(find.text('Kullanıcılar').last);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBadge, '4'), findsOneWidget);
    });

    testWidgets('girişsiz kişi giriş yapıp aynı ekranda kalınca', (tester) async {
      setScreen(tester, const Size(360, 640));
      app = TestApp(
        badges: {
          Visitor.player: {AppRoutes.notifications: (_) async => 7},
        },
      );
      await app.pump(tester);
      await app.go(tester, AppRoutes.pitches);
      expect(find.byType(AppBadge), findsNothing);

      await app.logIn(tester, Visitor.player, returnTo: AppRoutes.pitches);
      expect(app.location, AppRoutes.pitches);
      expect(find.widgetWithText(AppBadge, '7'), findsOneWidget);
    });

    testWidgets('alt menülü ekrana geri dönünce', (tester) async {
      await open(tester);
      await app.push(tester, AppRoutes.businessCalendar(5));
      answer(2);
      await app.back(tester);
      expect(find.widgetWithText(AppBadge, '2'), findsOneWidget);
    });
  });

  testWidgets('yenilenemezse eski sayı kalır, hata görünmez', (tester) async {
    await open(tester);
    app.fakeApi.when('GET', businessesCountPath, 500);
    await app.reopen(tester);

    expect(app.fakeApi.requests, hasLength(4));
    expect(find.widgetWithText(AppBadge, '3'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-10: yöneticide okunmamış bildirim sayısı istenmez', (tester) async {
    await open(tester);
    expect(app.fakeApi.countOf('GET', unreadCountPath), 0);
  });

  for (final visitor in Visitor.values) {
    if (visitor == Visitor.admin) continue;
    testWidgets('FR-10: ${visitor.name} yalnız kendi rozetinin sayısını ister', (tester) async {
      app = TestApp(badges: badgeSources);
      app.fakeApi.answerUnread(3);
      await app.pump(tester);
      if (visitor != Visitor.guest) await app.logIn(tester, visitor);
      await app.go(tester, visitor.home);
      await app.reopen(tester);
      if (visitor == Visitor.guest) {
        expect(app.fakeApi.requests, isEmpty);
      } else {
        expect(app.fakeApi.sentRequests.toSet(), {'GET $unreadCountPath'});
        final button = tester.getRect(find.widgetWithText(InkWell, 'Bildirimler').last);
        expect(find.widgetWithText(AppBadge, '3'), findsOneWidget);
        expect(button.contains(tester.getCenter(find.byType(AppBadge))), isTrue);
      }
    });
  }

  group('geç gelen sayı', () {
    /// Bekletilen yenilemeyi başlatır; dönen cevap sonra verilir.
    Future<HeldReply> openHeld(WidgetTester tester) async {
      app = TestApp(badges: badgeSources);
      answerComplaints(0);
      app.fakeApi.reply(200, {'count': 3});
      await app.pump(tester);
      await app.logIn(tester, Visitor.admin);
      final late = app.fakeApi.hold();
      app.badges.refresh();
      await tester.pumpAndSettle();
      return late;
    }

    testWidgets('oturum bu sırada değiştiyse yazılmaz', (tester) async {
      final late = await openHeld(tester);
      await app.session.open('yeni', sessionUserOf(Visitor.admin));
      late.reply(200, {'count': 9});
      await tester.pumpAndSettle();
      expect(app.badges.countOf(AppRoutes.businesses), 3);
    });

    testWidgets('sonraki isteğin cevabını ezmez', (tester) async {
      final late = await openHeld(tester);
      app.fakeApi.reply(200, {'count': 2});
      app.badges.refresh();
      await tester.pumpAndSettle();

      late.reply(200, {'count': 3});
      await tester.pumpAndSettle();
      expect(app.badges.countOf(AppRoutes.businesses), 2);
    });
  });

  testWidgets('çıkış yapınca sayılar silinir', (tester) async {
    await open(tester);
    await app.session.close();
    await tester.pumpAndSettle();
    expect(app.badges.countOf(AppRoutes.businesses), 0);
  });
}
