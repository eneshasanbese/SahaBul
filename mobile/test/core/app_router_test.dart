import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/role_menus.dart';
import 'package:sahabul/widgets/app_menu.dart';

import '../support/test_app.dart';

const _guest = Visitor.guest;
const _player = Visitor.player;
const _pendingOwner = Visitor.pendingOwner;
const _owner = Visitor.owner;
const _employee = Visitor.employee;
const _admin = Visitor.admin;

/// Denenen adres → kime açık. Prompt 04'ün tablosundan elle yazılmıştır.
const _openTo = <String, Set<Visitor>>{
  '/login': {_guest},
  '/register': {_guest},
  '/password-reset': {_guest},
  '/invitation': {_guest, _player},
  '/account': {_player, _pendingOwner, _owner, _employee, _admin},
  '/notifications': {_player, _pendingOwner, _owner, _employee},
  '/pitches': {_guest, _player},
  '/pitches/5': {_guest, _player},
  '/pitches/5/reviews': {_guest, _player, _owner, _employee},
  '/bookings/5/payment': {_player},
  '/bookings': {_player},
  '/bookings/5': {_player, _owner, _employee, _admin},
  '/ads': {_player},
  '/ads/5': {_player},
  '/bookings/5/new-ad': {_player},
  '/business': {_pendingOwner},
  '/account/business': {_owner},
  '/calendar': {_owner, _employee},
  '/businesses/5/calendar': {_admin},
  '/my-pitches': {_owner, _employee},
  '/my-pitches/new': {_owner},
  '/my-pitches/5': {_owner, _employee},
  '/account/employees': {_owner},
  '/reports': {_owner},
  '/businesses': {_admin},
  '/users': {_admin},
  '/complaints': {_admin},
};

const _menuPaths = {
  '/account',
  '/notifications',
  '/pitches',
  '/bookings',
  '/ads',
  '/business',
  '/calendar',
  '/my-pitches',
  '/reports',
  '/businesses',
  '/users',
  '/complaints',
};

const _homes = {
  _guest: '/login',
  _player: '/pitches',
  _pendingOwner: '/business',
  _owner: '/calendar',
  _employee: '/calendar',
  _admin: '/businesses',
};

void main() {
  test('AppScreen 24 ekranın hepsini ve tablodaki 27 adresi içerir', () {
    expect(
      {for (final screen in AppScreen.values) screen.number},
      {for (var number = 1; number <= 24; number++) number},
    );
    expect([for (final screen in AppScreen.values) _sampleOf(screen)], _openTo.keys);
  });

  test('AppRoutes kimlikli adresleri üretir', () {
    expect(AppRoutes.pitch(5), '/pitches/5');
    expect(
      AppRoutes.pitch(5, date: DateTime(2026, 12, 6), hour: 21),
      '/pitches/5?date=2026-12-06&hour=21',
    );
    expect(AppRoutes.pitchReviews(5), '/pitches/5/reviews');
    expect(AppRoutes.booking(5), '/bookings/5');
    expect(AppRoutes.payment(5), '/bookings/5/payment');
    expect(AppRoutes.newAd(5), '/bookings/5/new-ad');
    expect(AppRoutes.ad(5), '/ads/5');
    expect(AppRoutes.editPitch(5), '/my-pitches/5');
    expect(AppRoutes.editPitch(9, tab: 'hours'), '/my-pitches/9?tab=hours');
    expect(AppRoutes.businessCalendar(5), '/businesses/5/calendar');
  });

  for (final visitor in Visitor.values) {
    final home = _homes[visitor]!;

    Future<TestApp> start(WidgetTester tester) async {
      final app = TestApp();
      await app.pump(tester);
      if (visitor != _guest) await app.logIn(tester, visitor);
      return app;
    }

    void expectScreen(TestApp app, String path, {required String reason}) {
      expect(app.location, path, reason: reason);
      expect(find.text(_screenNamed(path)), findsWidgets, reason: reason);
      expect(
        find.byType(AppMenu),
        _menuPaths.contains(path) ? findsOneWidget : findsNothing,
        reason: '$reason, alt menü',
      );
    }

    testWidgets('${visitor.name}: go yalnız açık adresleri açar', (tester) async {
      final app = await start(tester);
      expectScreen(app, home, reason: 'açılış');

      for (final MapEntry(key: path, value: visitors) in _openTo.entries) {
        await app.go(tester, path);
        expectScreen(app, visitors.contains(visitor) ? path : home, reason: 'go $path');
        expect(app.canPop, isFalse, reason: 'go $path');
      }
    });

    testWidgets('${visitor.name}: push yalnız açık adresleri açar', (tester) async {
      final app = await start(tester);
      final detail = _openTo.keys.firstWhere(
        (path) => !_menuPaths.contains(path) && path != home && _openTo[path]!.contains(visitor),
        orElse: () => home,
      );

      for (final MapEntry(key: path, value: visitors) in _openTo.entries) {
        final open = visitors.contains(visitor);
        if (_menuPaths.contains(path) && open) continue;
        if (path == home || path == detail) continue;

        await app.go(tester, home);
        if (detail != home) await app.push(tester, detail);
        await app.push(tester, path);

        expectScreen(app, open ? path : home, reason: 'push $path');
        expect(app.canPop, open, reason: 'push $path, geri dönülecek ekran');
      }
    });

    testWidgets('${visitor.name}: tanınmayan adres ilk ekranı açar', (tester) async {
      final app = await start(tester);
      for (final path in ['/unknown', '/pitches/abc', '/bookings/5/unknown']) {
        await app.go(tester, path);
        expectScreen(app, home, reason: 'go $path');
        await app.push(tester, path);
        expectScreen(app, home, reason: 'push $path');
        expect(app.canPop, isFalse, reason: 'push $path');
      }
    });

    testWidgets('${visitor.name}: her menü düğmesi kendi ekranını açar', (tester) async {
      final app = await start(tester);
      for (final item in RoleMenus.of(visitor)) {
        await app.go(tester, visitor == _guest ? '/pitches' : home);
        await tester.tap(
          find.descendant(of: find.byType(AppMenu), matching: find.text(item.label)),
        );
        await tester.pumpAndSettle();
        expectScreen(app, item.path, reason: 'menü ${item.label}');
      }
    });
  }

  testWidgets('geri tuşu açan ekrana döner, kapanan ekrana dönmez', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await app.logIn(tester, _player);

    await app.push(tester, '/pitches/5');
    await app.push(tester, '/bookings/9/payment');
    app.router.router.pushReplacement('/bookings/9');
    await tester.pumpAndSettle();
    expect(app.location, '/bookings/9');

    await app.back(tester);
    expect(app.location, '/pitches/5');
    await app.back(tester);
    expect(app.location, '/pitches');
  });

  testWidgets('menü ekranının durumu ekranlar arasında geçince korunur', (tester) async {
    final app = TestApp(screens: {'/bookings': (_, _) => const _Counter()});
    await app.pump(tester);
    await app.logIn(tester, _player);

    await app.go(tester, '/bookings');
    await tester.tap(find.text('sayaç 0'));
    await app.go(tester, '/ads');
    await app.go(tester, '/bookings');

    expect(find.text('sayaç 1'), findsOneWidget);
  });

  testWidgets('oturum düşünce pencere dahil her şey kapanır, Giriş açılır', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await app.logIn(tester, _player);
    await app.push(tester, '/bookings/9');
    await _openDialog(tester, over: 'Rezervasyon ayrıntısı');

    await app.session.expire(TestApp.sessionToken);
    await tester.pumpAndSettle();

    expect(find.text('pencere'), findsNothing);
    expect(app.location, '/login');
    expect(app.canPop, isFalse);
    expect(app.session.expired, isTrue);
    expect(await app.store.readToken(), isNull);
  });

  testWidgets('çıkış onayı isteyen ekran, oturum düşünce sormadan kapanır', (tester) async {
    var asked = false;
    final app = TestApp(
      screens: {
        '/invitation': (_, _) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) => asked = asked || !didPop,
          child: const Scaffold(body: Text('form')),
        ),
      },
    );
    await app.pump(tester);
    await app.logIn(tester, _player);
    await app.push(tester, '/invitation');

    await app.session.close();
    await tester.pumpAndSettle();

    expect(app.location, '/login');
    expect(asked, isFalse);
  });

  testWidgets('yeniden girişte menü ekranı baştan açılır', (tester) async {
    final app = TestApp(screens: {'/bookings': (_, _) => const _Counter()});
    await app.pump(tester);
    await app.logIn(tester, _player);
    await app.go(tester, '/bookings');
    await tester.tap(find.text('sayaç 0'));

    await app.session.expire(TestApp.sessionToken);
    await tester.pumpAndSettle();
    await app.logIn(tester, _player);
    await app.go(tester, '/bookings');

    expect(app.session.expired, isFalse);
    expect(find.text('sayaç 0'), findsOneWidget);
  });

  testWidgets('girişsiz gezilen menü ekranı girişten sonra baştan açılır', (tester) async {
    final app = TestApp(screens: {'/pitches': (_, _) => const _Counter()});
    await app.pump(tester);
    await app.go(tester, '/pitches');
    await tester.tap(find.text('sayaç 0'));
    await app.push(tester, '/login');

    await app.logIn(tester, _player);

    expect(app.location, '/pitches');
    expect(find.text('sayaç 0'), findsOneWidget);
  });

  group('returnTo', () {
    const target = '/pitches/5?date=2026-12-26&hour=21';

    testWidgets('oyuncuda saha sayfasını ilk ekranın üstünde açar', (tester) async {
      final app = TestApp();
      await app.pump(tester);

      await app.logIn(tester, _player, returnTo: target);
      expect(app.location, target);

      await app.back(tester);
      expect(app.location, '/pitches');
      expect(app.canPop, isFalse);
    });

    testWidgets('adres kişiye kapalıysa yalnız ilk ekran açılır', (tester) async {
      final app = TestApp();
      await app.pump(tester);

      await app.logIn(tester, _owner, returnTo: target);

      expect(app.location, '/calendar');
      expect(app.canPop, isFalse);
    });

    testWidgets('bir kez kullanılır', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await app.logIn(tester, _player, returnTo: target);

      await app.session.close();
      await tester.pumpAndSettle();
      expect(app.location, '/login');

      await app.logIn(tester, _player);

      expect(app.location, '/pitches');
    });
  });

  testWidgets('openFromHome ilk ekranda ve menü ekranında üst üste ekran açmaz', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await app.logIn(tester, _player);
    await app.push(tester, '/ads/5');

    for (final path in ['/pitches', '/bookings']) {
      app.router.openFromHome(path);
      await tester.pumpAndSettle();
      expect(app.location, path);
      expect(app.canPop, isFalse, reason: path);
    }
  });

  testWidgets('businessApproved değişince menü ve ilk ekran değişir', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await app.logIn(tester, _pendingOwner);
    expect(app.location, '/business');
    await _openDialog(tester, over: 'Bildirimler');

    app.session.updateUser(sessionUserOf(_owner));
    await tester.pumpAndSettle();
    expect(app.location, '/calendar');
    expect(find.text('Raporlar'), findsOneWidget);
    expect(find.text('pencere'), findsNothing);

    app.session.updateUser(sessionUserOf(_pendingOwner));
    await tester.pumpAndSettle();
    expect(app.location, '/business');
    expect(find.text('Raporlar'), findsNothing);
  });
}

String _sampleOf(AppScreen screen) => screen.path.replaceAll(RegExp(r':\w+\(\\d\+\)'), '5');

String _screenNamed(String path) =>
    AppScreen.values.firstWhere((screen) => _sampleOf(screen) == path).name;

Future<void> _openDialog(WidgetTester tester, {required String over}) async {
  showDialog<void>(context: tester.element(find.text(over)), builder: (_) => const Text('pencere'));
  await tester.pumpAndSettle();
  expect(find.text('pencere'), findsOneWidget);
}

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(onPressed: () => setState(() => _count++), child: Text('sayaç $_count')),
  );
}
