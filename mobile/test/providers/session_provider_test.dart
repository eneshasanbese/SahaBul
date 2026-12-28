import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/session_user.dart';

import '../support/broken_storage.dart';
import '../support/test_app.dart';

const _player = SessionUser(role: UserRole.player);

void main() {
  test('open anahtarı saklar, close yalnız anahtarı siler', () async {
    final app = TestApp(stored: {'theme_mode': 'dark'});

    await app.session.open('abc', _player);
    expect(app.session.token, 'abc');
    expect(app.session.user, _player);
    expect(await app.store.readToken(), 'abc');

    await app.session.close();
    expect(app.session.token, isNull);
    expect(app.session.user, isNull);
    expect(app.session.expired, isFalse);
    expect(await app.store.readToken(), isNull);
    expect(await app.store.readTheme(), 'dark');
  });

  test('expire oturumu kapatır, sonraki open expired bilgisini sıfırlar', () async {
    final app = TestApp();
    await app.session.open('abc', _player);

    await app.session.expire('abc');
    expect(app.session.user, isNull);
    expect(app.session.expired, isTrue);
    expect(await app.store.readToken(), isNull);

    await app.session.open('def', _player);
    expect(app.session.expired, isFalse);
  });

  test('eski anahtarla expire yeni oturumu kapatmaz', () async {
    final app = TestApp();
    await app.session.open('eski', _player);
    await app.session.close();
    await app.session.open('yeni', _player);

    await app.session.expire('eski');

    expect(app.session.token, 'yeni');
    expect(app.session.expired, isFalse);
    expect(await app.store.readToken(), 'yeni');
  });

  test('updateUser açık oturumda kişiyi günceller, oturum yoksa bir şey yapmaz', () async {
    final app = TestApp();
    const approved = SessionUser(role: UserRole.owner, businessApproved: true);
    app.session.updateUser(approved);
    expect(app.session.user, isNull);

    await app.session.open('abc', const SessionUser(role: UserRole.owner));
    app.session.updateUser(approved);
    expect(app.session.user, approved);
    expect(app.session.token, 'abc');
  });

  test('depo hata verse de oturum açılır ve kapanır', () async {
    final app = TestApp();
    breakSecureStorage();

    await app.session.open('abc', _player);
    expect(app.session.token, 'abc');

    await app.session.close();
    expect(app.session.user, isNull);
  });

  test('oturum kapanınca menü rozetleri sıfırlanır', () async {
    final app = TestApp();
    await app.session.open('abc', _player);
    app.badges.setCount(AppRoutes.notifications, 3);
    expect(app.badges.countOf(AppRoutes.notifications), 3);

    app.session.updateUser(_player);
    expect(app.badges.countOf(AppRoutes.notifications), 3);

    await app.session.close();
    expect(app.badges.countOf(AppRoutes.notifications), 0);
  });
}
