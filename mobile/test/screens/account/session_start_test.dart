import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/providers/session_provider.dart';
import 'package:sahabul/screens/account/login_screen.dart';
import 'package:sahabul/widgets/account/splash_view.dart';

import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _expiredText = 'Oturumun kapandı. Yeniden giriş yap.';

void main() {
  TestApp appWithToken() =>
      TestApp(screens: screenBuilders, stored: {'session_token': TestApp.sessionToken});

  testWidgets('FR-06: anahtar yoksa istek gitmeden Giriş açılır', (tester) async {
    final app = TestApp(screens: screenBuilders);
    await app.pump(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text(_expiredText), findsNothing);
    expect(app.fakeApi.requests, isEmpty);
  });

  for (final visitor in Visitor.values.where((visitor) => visitor != Visitor.guest)) {
    testWidgets('FR-06: ${visitor.name} oturumu ilk ekranda sürer, Giriş hiç çizilmez', (
      tester,
    ) async {
      final app = appWithToken();
      final account = app.fakeApi.hold();
      await app.pump(tester, settle: false);
      await tester.pump(const Duration(seconds: 5));

      expect(find.byType(SplashView), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      final request = app.fakeApi.requests.single;
      expect('$request', 'GET /api/account');
      expect(request.authorization, 'Bearer ${TestApp.sessionToken}');

      account.reply(200, accountJson(visitor));
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byType(LoginScreen), findsNothing, reason: '$frame. kare');
      }

      expect(find.byType(SplashView), findsNothing);
      expect(app.location, visitor.home);
      expect(app.canPop, isFalse);
      expect(app.session.user, sessionUserOf(visitor));
    });
  }

  testWidgets('FR-06: 401 anahtarı siler, Giriş oturum düşmesi şeridiyle açılır', (tester) async {
    final app = appWithToken();
    app.fakeApi.error('UNAUTHENTICATED', status: 401);
    await app.pump(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(stripText(_expiredText), findsOneWidget);
    expect(await app.store.readToken(), isNull);
  });

  final failures = <String, (void Function(TestApp), String)>{
    'bağlantı yok': ((app) => app.fakeApi.offline(), 'Bağlantı kurulamadı'),
    '500': ((app) => app.fakeApi.reply(500), 'Bir sorun oluştu'),
    'tanınmayan 4xx': ((app) => app.fakeApi.error('FORBIDDEN', status: 403), 'Bir sorun oluştu'),
    'okunamayan cevap': ((app) => app.fakeApi.reply(200, {'role': 'GUEST'}), 'Bir sorun oluştu'),
  };
  for (final MapEntry(key: name, value: (fail, title)) in failures.entries) {
    testWidgets('FR-06: $name → durum görünümü, anahtar durur, yeniden denenir', (tester) async {
      final app = appWithToken();
      fail(app);
      await app.pump(tester);

      expect(find.text(title), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(await app.store.readToken(), TestApp.sessionToken);

      final account = app.fakeApi.hold();
      await tester.submit('Yeniden dene', settle: false);
      expect(find.byType(SplashView), findsOneWidget);

      account.reply(200, accountJson(Visitor.player));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.pitches);
    });
  }

  testWidgets('Starting durumunda start dinleyicilere haber vermez', (tester) async {
    final app = TestApp();
    final states = <StartState>[];
    app.session.addListener(() => states.add(app.session.startState));

    await app.session.start(() async => sessionUserOf(Visitor.player));

    expect(states, [isA<Started>()]);
  });

  testWidgets('açılış görünümünde durum çubuğunun simgeleri açık renktir', (tester) async {
    setScreen(tester, const Size(360, 640));
    setSystemBars(tester, top: 24);
    final app = appWithToken();
    final account = app.fakeApi.hold();
    await app.pump(tester, settle: false);
    await tester.pump(const Duration(seconds: 1));

    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);

    account.reply(200, accountJson(Visitor.player));
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.dark);
  });
}
