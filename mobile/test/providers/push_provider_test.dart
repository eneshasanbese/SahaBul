import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/services/push_messaging.dart';

import '../support/business_json.dart';
import '../support/fake_push.dart';
import '../support/form_tester.dart';
import '../support/notification_screen.dart';
import '../support/screen.dart';
import '../support/test_app.dart';

void main() {
  late TestApp app;
  const bearer = 'Bearer ${TestApp.sessionToken}';

  /// Bütün ekranlar geçicidir. [stored] verilirse kayıtlı oturum [stored]'ındır.
  Future<void> open(WidgetTester tester, FakePush push, {Visitor? stored}) async {
    setScreen(tester, const Size(360, 740));
    app = TestApp(
      screens: {AppRoutes.business: screenBuilders[AppRoutes.business]!},
      stored: {if (stored != null) 'session_token': TestApp.sessionToken},
      push: push,
    );
    app.fakeApi
      ..when('PUT', deviceTokenPath, 204)
      ..when('POST', readPath(12), 204)
      ..when('GET', '/api/business', 200, businessJson('REJECTED'));
    if (stored != null) app.fakeApi.when('GET', '/api/account', 200, accountJson(stored));
    await app.pump(tester);
    await tester.settleAfterFrame();
  }

  Future<void> logIn(WidgetTester tester, Visitor visitor, {String? token}) async {
    await app.session.open(token ?? TestApp.sessionToken, sessionUserOf(visitor));
    await tester.settleAfterFrame();
  }

  Future<void> logOut(WidgetTester tester) async {
    await app.session.close();
    await tester.settleAfterFrame();
  }

  Future<void> reopen(WidgetTester tester) async {
    await app.reopen(tester);
    await tester.settleAfterFrame();
  }

  group('FR-56: izin ve anahtar:', () {
    testWidgets('girişten önce sorulmaz, ilk ekran çizilince bir kez sorulur', (tester) async {
      final push = FakePush.notAsked();
      await open(tester, push);
      await reopen(tester);
      expect(push.calls, isEmpty);

      await app.session.open(TestApp.sessionToken, sessionUserOf(Visitor.player));
      expect(push.calls, isEmpty);
      await tester.settleAfterFrame();
      expect(app.location, AppRoutes.pitches);
      expect(push.calls, ['permission', 'requestPermission', 'register']);
      expect(app.fakeApi.savedTokens, [(FakePush.token, bearer)]);
    });

    testWidgets('pencere açıkken öne gelince ikinci kez sorulmaz', (tester) async {
      final push = FakePush.notAsked()..dialog = Completer();
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await reopen(tester);
      expect(push.count('requestPermission'), 1);

      push.dialog!.complete();
      await tester.settleAfterFrame();
      expect(app.fakeApi.savedTokens, hasLength(1));
    });

    testWidgets('reddedilince bir daha sorulmaz, ayarlardan verilince kaydolur', (tester) async {
      final push = FakePush.notAsked(answer: PushPermission.denied);
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await reopen(tester);
      await logOut(tester);
      await logIn(tester, Visitor.player, token: 'ikinci');
      expect(push.count('requestPermission'), 1);
      expect(push.count('register'), 0);
      expect(app.fakeApi.savedTokens, isEmpty);

      push.state = PushPermission.granted;
      await reopen(tester);
      expect(app.fakeApi.savedTokens, [(FakePush.token, 'Bearer ikinci')]);
    });

    testWidgets('kayıtlı oturumla açılışta gönderilir, aynı oturumda yinelenmez', (tester) async {
      final push = FakePush();
      await open(tester, push, stored: Visitor.player);
      expect(push.calls, ['permission', 'register']);
      expect(app.fakeApi.savedTokens, [(FakePush.token, bearer)]);

      await reopen(tester);
      expect(app.fakeApi.savedTokens, hasLength(1));
      push.sendId('yeni-anahtar');
      await tester.settleAfterFrame();
      expect(app.fakeApi.savedTokens.last, ('yeni-anahtar', bearer));
    });

    testWidgets('kaydedilemezse şerit çıkmaz, öne gelince yeniden denenir', (tester) async {
      await open(tester, FakePush());
      app.fakeApi.when('PUT', deviceTokenPath, 409, {'code': 'CONFLICT'});
      await logIn(tester, Visitor.player);
      expect(app.fakeApi.savedTokens, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);

      app.fakeApi.when('PUT', deviceTokenPath, 204);
      await reopen(tester);
      expect(app.fakeApi.savedTokens, hasLength(2));
      await reopen(tester);
      expect(app.fakeApi.savedTokens, hasLength(2));
    });

    testWidgets('başka hesapla girilince yeni oturumla gider, oturumsuz gitmez', (tester) async {
      final push = FakePush();
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await logOut(tester);
      push.sendId('oturumsuz');
      await tester.settleAfterFrame();
      expect(app.fakeApi.savedTokens, hasLength(1));

      await logIn(tester, Visitor.employee, token: 'ikinci');
      expect(app.fakeApi.savedTokens, [
        (FakePush.token, bearer),
        (FakePush.token, 'Bearer ikinci'),
      ]);
    });

    testWidgets('pencere açıkken hesap değişirse yeni oturumla gider', (tester) async {
      final push = FakePush.notAsked()..dialog = Completer();
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await logOut(tester);
      await logIn(tester, Visitor.owner, token: 'ikinci');
      push.dialog!.complete();
      await tester.settleAfterFrame();
      expect(app.fakeApi.savedTokens, [(FakePush.token, 'Bearer ikinci')]);
      expect(push.count('requestPermission'), 1);
    });

    testWidgets('pencere açıkken çıkılırsa sonraki girişte kaydolur', (tester) async {
      final push = FakePush.notAsked()..dialog = Completer();
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await logOut(tester);
      push.dialog!.complete();
      await tester.settleAfterFrame();
      expect(push.count('register'), 0);

      await logIn(tester, Visitor.player, token: 'ikinci');
      expect(app.fakeApi.savedTokens, [(FakePush.token, 'Bearer ikinci')]);
      expect(push.count('requestPermission'), 1);
    });

    testWidgets('yöneticiden izin istenmez, anahtarı gönderilmez', (tester) async {
      final push = FakePush.notAsked();
      await open(tester, push);
      await logIn(tester, Visitor.admin);
      push.sendId('yonetici');
      await reopen(tester);
      expect(push.calls, isEmpty);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('oturum sorulamadıysa izin sorulmaz', (tester) async {
      final push = FakePush.notAsked();
      setScreen(tester, const Size(360, 740));
      app = TestApp(stored: {'session_token': TestApp.sessionToken}, push: push);
      app.fakeApi.when('GET', '/api/account', 500);
      await app.pump(tester);
      await tester.settleAfterFrame();
      expect(push.calls, isEmpty);
    });
  });

  group('FR-57: dokunulan bildirim:', () {
    testWidgets('uygulama arkadayken ekranı açar, okunmuş yapar', (tester) async {
      final push = FakePush();
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await app.go(tester, AppRoutes.account);
      push.tap(pushData('BOOKING'));
      await tester.settleAfterFrame();

      expect(app.location, AppRoutes.booking(40));
      expect(app.fakeApi.countOf('POST', readPath(12)), 1);
      await app.back(tester);
      expect(app.location, AppRoutes.pitches);
    });

    for (final (target, pitchId, visitor, address) in const [
      ('BOOKING', null, Visitor.employee, '/bookings/40'),
      ('AD', null, Visitor.player, '/ads/40'),
      ('REVIEW', '3', Visitor.owner, '/pitches/3/reviews'),
      ('BUSINESS', null, Visitor.owner, '/account/business'),
    ]) {
      testWidgets('kapalı uygulamada $target ${visitor.name} için $address açar', (tester) async {
        final push = FakePush(launch: pushData(target, pitchId: pitchId));
        await open(tester, push, stored: visitor);
        expect(app.location, address);
        expect(app.fakeApi.countOf('POST', readPath(12)), 1);
        await app.back(tester);
        expect(app.location, visitor.home);
        expect(app.canPop, isFalse);
      });
    }

    testWidgets('okunmuş isteği bitince, hata alsa da rozet yenilenir', (tester) async {
      final push = FakePush();
      final notifications = await startNotifications(tester, push: push);
      final api = notifications.fakeApi;
      for (final fail in [false, true]) {
        final answer = api.hold();
        push.tap(pushData('BOOKING'));
        await tester.settleAfterFrame();
        final before = api.countOf('GET', unreadCountPath);
        fail ? answer.reply(500) : answer.reply(204);
        await tester.settleAfterFrame();
        expect(api.countOf('GET', unreadCountPath), before + 1, reason: 'hata: $fail');
        expect(find.byType(SnackBar), findsNothing);
      }
    });

    testWidgets('onaylanmamış sahipte başvuru sonucu İşletmem\'i yeniler', (tester) async {
      final push = FakePush();
      await open(tester, push);
      await logIn(tester, Visitor.pendingOwner);
      final before = app.fakeApi.countOf('GET', '/api/business');
      push.tap(pushData('BUSINESS'));
      await reopen(tester);
      expect(app.location, AppRoutes.business);
      expect(app.canPop, isFalse);
      expect(app.fakeApi.countOf('GET', '/api/business'), greaterThan(before));
    });

    testWidgets('oturum sorulamadıysa "Yeniden dene"den sonra açılır', (tester) async {
      setScreen(tester, const Size(360, 740));
      app = TestApp(
        stored: {'session_token': TestApp.sessionToken},
        push: FakePush(launch: pushData('BOOKING')),
      );
      app.fakeApi
        ..when('GET', '/api/account', 500)
        ..when('PUT', deviceTokenPath, 204)
        ..when('POST', readPath(12), 204);
      await app.pump(tester);
      await tester.settleAfterFrame();
      expect(app.fakeApi.countOf('POST', readPath(12)), 0);

      app.fakeApi.when('GET', '/api/account', 200, accountJson(Visitor.player));
      await tester.submit('Yeniden dene');
      await tester.settleAfterFrame();
      expect(app.location, AppRoutes.booking(40));
    });

    testWidgets('oturum yoksa Giriş açılır, sonraki girişte hedef açılmaz', (tester) async {
      await open(tester, FakePush(launch: pushData('BOOKING')));
      expect(app.location, AppRoutes.login);
      await logIn(tester, Visitor.player);
      expect(app.location, AppRoutes.pitches);
      expect(app.fakeApi.countOf('POST', readPath(12)), 0);
    });

    testWidgets('role kapalı hedefte yalnız ilk ekran açılır', (tester) async {
      final push = FakePush();
      await open(tester, push);
      await logIn(tester, Visitor.employee);
      await app.go(tester, AppRoutes.account);
      app.fakeApi.when('POST', readPath(12), 404, {'code': 'NOT_FOUND'});
      push.tap(pushData('AD'));
      await tester.settleAfterFrame();
      expect(app.location, AppRoutes.calendar);
      expect(app.canPop, isFalse);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('eksik ve tanınmayan veri uygulamayı değiştirmez', (tester) async {
      final push = FakePush();
      await open(tester, push);
      await logIn(tester, Visitor.player);
      await app.go(tester, AppRoutes.account);
      for (final data in [
        <String, dynamic>{},
        pushData('YENI_HEDEF'),
        pushData('REVIEW'),
        pushData('BOOKING')..['targetId'] = 'x',
      ]) {
        push.tap(data);
        await tester.settleAfterFrame();
        expect(app.location, AppRoutes.account, reason: '$data');
      }
      expect(app.fakeApi.countOf('POST', readPath(12)), 0);
    });
  });
}
