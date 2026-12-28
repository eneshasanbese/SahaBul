import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/refresh_on_return.dart';

import '../support/test_app.dart';

void main() {
  late int returns;
  late TestApp app;

  Future<void> openBookings(WidgetTester tester) async {
    returns = 0;
    app = TestApp(
      screens: {
        '/bookings': (_, _) => RefreshOnReturn(
          onReturn: () => returns++,
          child: const Scaffold(body: Text('liste')),
        ),
      },
    );
    await app.pump(tester);
    await app.logIn(tester, Visitor.player);
    await app.go(tester, '/bookings');
  }

  testWidgets('ilk açılışta çağrılmaz, alt menüyle dönünce bir kez çağrılır', (tester) async {
    await openBookings(tester);
    expect(returns, 0);

    await app.go(tester, '/ads');
    expect(returns, 0);
    await app.go(tester, '/bookings');
    expect(returns, 1);
  });

  testWidgets('geri tuşuyla dönünce bir kez çağrılır', (tester) async {
    await openBookings(tester);

    await app.push(tester, '/bookings/9');
    expect(returns, 0);
    await app.back(tester);
    expect(returns, 1);
  });

  testWidgets('pencere kapanınca ve tema değişince çağrılmaz', (tester) async {
    await openBookings(tester);

    showDialog<void>(
      context: tester.element(find.text('liste')),
      builder: (_) => const Text('pencere'),
    );
    await tester.pumpAndSettle();
    await app.back(tester);
    expect(find.text('pencere'), findsNothing);

    await app.theme.select(ThemeMode.dark);
    await tester.pumpAndSettle();

    expect(returns, 0);
  });
}
