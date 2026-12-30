import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/paged_provider.dart';
import 'package:sahabul/core/view_state.dart';
import 'package:sahabul/models/user_summary.dart';
import 'package:sahabul/providers/users_provider.dart';
import 'package:sahabul/repositories/user_admin_repository.dart';

import '../support/business_json.dart';
import '../support/staff_screen.dart' show SentRequests;
import '../support/test_app.dart';
import '../support/users_screen.dart';

void main() {
  late TestApp app;
  late UsersProvider provider;

  setUp(() {
    app = TestApp();
    provider = UsersProvider(UserAdminRepository(app.api));
    addTearDown(provider.dispose);
  });

  List<UserSummary> users() => switch (provider.state) {
    DataState<PagedData<UserSummary>>(:final data) => data.items,
    _ => const [],
  };

  test('FR-61: liste yüklenirken biten askıya alma, eski cevapla geri dönmez', () async {
    final oldList = app.fakeApi.hold();
    final loading = provider.load();
    await pumpEventQueue();

    app.fakeApi
      ..reply(200, suspendedJson(1))
      ..reply(200, pageJson([suspendedJson(1), userJson(2)]));
    expect((await provider.suspend(1)).suspended, isTrue);
    await pumpEventQueue();
    expect([for (final user in users()) user.suspended], [true, false]);

    oldList.reply(200, pageJson([userJson(1), userJson(2)]));
    await loading;
    expect([for (final user in users()) user.suspended], [true, false]);
    expect(app.fakeApi.sentRequests.map((request) => request.split('?').first), [
      usersPath,
      suspendPath(1),
      usersPath,
    ]);
  });

  test('FR-61: liste yenilenirken biten işlemden sonra eski cevap yazılmaz', () async {
    app.fakeApi.reply(200, pageJson([suspendedJson(1)]));
    await provider.load();

    final oldList = app.fakeApi.hold();
    final refreshing = provider.refresh();
    await pumpEventQueue();
    app.fakeApi.reply(200, userJson(1));
    await provider.reactivate(1);
    oldList.reply(200, pageJson([suspendedJson(1)]));
    await refreshing;
    expect(users().single.suspended, isFalse);
  });

  test('ekran kapanınca bekleyen arama gitmez', () async {
    final closed = UsersProvider(UserAdminRepository(app.api))
      ..searchChanged('burak')
      ..dispose();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(closed.search, isEmpty);
    expect(app.fakeApi.requests, isEmpty);
  });
}
