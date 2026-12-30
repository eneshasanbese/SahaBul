import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/user_card.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';
import '../../support/users_screen.dart';

final _longName = 'Çok Uzun Adlı Bir Kullanıcı '.padRight(97, 'ğ');
final _longEmail = '${'uzun'.padRight(63, 'a')}@example.com';

/// Ekranı ve üç penceresini uzun ad ve e-postayla, klavye kapalı ve açıkken açar.
/// Taşma, Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  test('denenen ad ve e-posta en uzun hâlindedir', () {
    expect((_longName.length, _longEmail.length), (97, 75));
  });

  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema '
          'taşma vermez',
          (tester) async {
            final app = await startUsers(tester, size: size, textScale: textScale);
            setSystemBars(tester, top: 24, bottom: 16);
            await app.theme.select(theme);
            await _list(tester, app);
            await _sheets(tester, app);
          },
        );
      }
    }
  }
}

const _owner = {'role': 'OWNER', 'businessApproved': true};

Map<String, dynamic> _user(int id, [Map<String, dynamic> changes = const {}]) =>
    userJson(id, {'fullName': _longName, 'email': _longEmail, ...changes});

Map<String, dynamic> _suspended(int id) => {
  ..._user(id, _owner),
  'suspendedAt': '2025-12-20T09:00:00Z',
};

Future<void> _list(WidgetTester tester, TestApp app) async {
  app.fakeApi.offline();
  await app.go(tester, AppRoutes.users);
  await _withKeyboard(tester, () async {
    app.fakeApi.reply(200, pageJson([]));
    await tester.searchUsers('yok');
    expect(find.text('Kullanıcı bulunamadı', skipOffstage: false), findsOneWidget);

    app.fakeApi.reply(
      200,
      pageJson([
        _user(1, {..._owner, 'status': 'UNVERIFIED'}),
        _suspended(2),
      ], totalItems: 12345678),
    );
    await tester.searchUsers('çok');
    expect(find.text('12.345.678 kullanıcı bulundu'), findsOneWidget);
  });
}

Future<void> _sheets(WidgetTester tester, TestApp app) async {
  Future<void> open(int id) async {
    final card = find.byWidgetPredicate((widget) => widget is UserCard && widget.user.id == id);
    await tester.dragUntilVisible(card, find.byType(ListView), const Offset(0, -60));
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  await open(1);
  await tester.ensureVisible(tester.inSheet(suspendButton));
  await tester.pumpAndSettle();
  await tester.tap(tester.inSheet(suspendButton));
  await tester.pumpAndSettle();
  app.fakeApi.offline();
  await tester.submit(suspendButton);
  expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
  app.fakeApi.reply(200, _suspended(1));
  await tester.submit(suspendButton);
  expect(stripText('$_longName askıya alındı.'), findsOneWidget);
  await tester.pumpAndSettle(const Duration(seconds: 6));

  await open(2);
  app.fakeApi.offline();
  await tester.submit(reactivateButton);
  expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
  app.fakeApi.reply(200, _user(2, _owner));
  await tester.submit(reactivateButton);
  expect(stripText('$_longName yeniden açıldı.'), findsOneWidget);
}

/// [action] sürerken klavye ekranın yaklaşık yarısını kaplar.
Future<void> _withKeyboard(WidgetTester tester, Future<void> Function() action) async {
  tester.view.viewInsets = FakeViewPadding(bottom: tester.view.physicalSize.height * 0.45);
  await tester.pumpAndSettle();
  await action();
  await tester.pumpAndSettle();
  tester.view.viewInsets = FakeViewPadding.zero;
  await tester.pumpAndSettle();
}
