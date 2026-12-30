import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/widgets/app_badge.dart';

import '../support/fake_api.dart';
import '../support/screen.dart';
import '../support/test_app.dart';

const _pendingCount = 'GET /api/admin/businesses/pending-count';

void main() {
  late TestApp app;

  void answer(int count) =>
      app.fakeApi.when('GET', '/api/admin/businesses/pending-count', 200, {'count': count});

  Future<void> open(WidgetTester tester, {int count = 3}) async {
    setScreen(tester, const Size(360, 640));
    app = TestApp(badges: badgeSources);
    answer(count);
    await app.pump(tester);
    await app.logIn(tester, Visitor.admin);
  }

  testWidgets('FR-75: yönetici girince bekleyen başvuru sayısını İşletmeler\'de görür', (
    tester,
  ) async {
    await open(tester);
    expect('${app.fakeApi.requests.single}', _pendingCount);
    expect(find.descendant(of: find.byType(AppBadge), matching: find.text('3')), findsOneWidget);
    final button = tester.getRect(find.widgetWithText(InkWell, 'İşletmeler').last);
    expect(button.contains(tester.getCenter(find.byType(AppBadge))), isTrue);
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
    app.fakeApi.when('GET', '/api/admin/businesses/pending-count', 500);
    await app.reopen(tester);

    expect(app.fakeApi.requests, hasLength(2));
    expect(find.widgetWithText(AppBadge, '3'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final visitor in Visitor.values) {
    if (visitor == Visitor.admin) continue;
    testWidgets('${visitor.name}: bekleyen başvuru sayısı istenmez', (tester) async {
      app = TestApp(badges: badgeSources);
      await app.pump(tester);
      if (visitor != Visitor.guest) await app.logIn(tester, visitor);
      await app.go(tester, visitor.home);
      await app.reopen(tester);
      expect(app.fakeApi.requests, isEmpty);
    });
  }

  group('geç gelen sayı', () {
    /// Bekletilen yenilemeyi başlatır; dönen cevap sonra verilir.
    Future<HeldReply> openHeld(WidgetTester tester) async {
      app = TestApp(badges: badgeSources);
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
