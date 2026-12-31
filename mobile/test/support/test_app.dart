import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sahabul/app.dart';
import 'package:sahabul/core/routing/app_router.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/models/session_user.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/providers/session_provider.dart';
import 'package:sahabul/providers/theme_provider.dart';
import 'package:sahabul/services/api_client.dart';
import 'package:sahabul/services/push_messaging.dart';
import 'package:sahabul/services/secure_store.dart';

import 'fake_api.dart';

const bookingDetailPath = r'/bookings/:bookingId(\d+)';
const pitchReviewsPath = r'/pitches/:pitchId(\d+)/reviews';
const adDetailPath = r'/ads/:adId(\d+)';
const newAdPath = r'/bookings/:bookingId(\d+)/new-ad';

/// Saha arama, Takvim, Bildirimler, Rezervasyon ayrıntısı ve Saha yorumları geçici
/// ekrandır. İlk ikisi oyuncunun, sahibin ve çalışanın ilk ekranıdır, diğerleri başka
/// ekranlardan açılır; başka ekranı deneyen test onların isteklerini beklemez.
final screensWithoutHomes = {
  for (final MapEntry(key: path, value: builder) in screenBuilders.entries)
    if (path != AppRoutes.pitches &&
        path != AppRoutes.notifications &&
        path != bookingDetailPath &&
        path != pitchReviewsPath &&
        !path.endsWith(AppRoutes.calendar))
      path: builder,
};

/// Sahte güvenli depo ve sahte backend ile bütün uygulama. [screens] verilmezse
/// bütün adresler geçici ekran açar, [badges] verilmezse rozet sayısı istenmez, [push]
/// verilmezse telefon bildirimi yoktur.
class TestApp {
  TestApp({
    Map<String, GoRouterWidgetBuilder> screens = const {},
    Map<String, String> stored = const {},
    BadgeSources badges = const {},
    this._push,
    FakeApi? fakeApi,
  }) : fakeApi = fakeApi ?? FakeApi() {
    FlutterSecureStorage.setMockInitialValues({...stored});
    this.badges = MenuBadgeProvider(session, api, sources: badges);
    router = AppRouter(session, screens: screens);
  }

  static const sessionToken = 'test-anahtari';

  final FakeApi fakeApi;
  final PushMessaging? _push;
  final store = const SecureStore();
  late final session = SessionProvider(store);
  late final theme = ThemeProvider(store);
  late final MenuBadgeProvider badges;
  late final AppRouter router;
  late final api = ApiClient(
    baseUrl: 'http://test',
    token: () => session.token,
    onExpired: session.expire,
    adapter: fakeApi,
  );

  String get location => router.router.state.uri.toString();
  bool get canPop => router.router.canPop();

  /// Açılış görünümünün işareti hiç durmaz; o dururken [settle] `false` verilir.
  Future<void> pump(WidgetTester tester, {bool settle = true}) async {
    await tester.pumpWidget(
      SahaBulApp(
        api: api,
        session: session,
        theme: theme,
        badges: badges,
        router: router,
        push: _push,
      ),
    );
    await (settle ? tester.pumpAndSettle() : tester.pump());
  }

  Future<void> logIn(WidgetTester tester, Visitor visitor, {String? returnTo}) async {
    await session.open(sessionToken, sessionUserOf(visitor), returnTo: returnTo);
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, String location) async {
    router.router.go(location);
    await tester.pumpAndSettle();
  }

  Future<void> push(WidgetTester tester, String location) async {
    router.router.push(location);
    await tester.pumpAndSettle();
  }

  /// Uygulama arkaya gider ve yeniden öne gelir.
  Future<void> reopen(WidgetTester tester) async {
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  /// Telefonun geri tuşu.
  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }
}

SessionUser sessionUserOf(Visitor visitor) => SessionUser.fromJson(accountJson(visitor));

/// Backend'in `AccountResponse` cevabı.
Map<String, dynamic> accountJson(Visitor visitor) {
  final (role, name) = switch (visitor) {
    Visitor.guest => throw ArgumentError('Girişsiz kişinin oturumu yoktur'),
    Visitor.player => (UserRole.player, 'Örnek Oyuncu'),
    Visitor.pendingOwner || Visitor.owner => (UserRole.owner, 'Örnek Sahip'),
    Visitor.employee => (UserRole.employee, 'Örnek Çalışan'),
    Visitor.admin => (UserRole.admin, 'admin'),
  };
  return {
    'fullName': name,
    'email': '${visitor.name.toLowerCase()}@example.com',
    'phone': visitor == Visitor.admin ? null : '+905550000001',
    'role': role.code,
    'businessApproved': visitor == Visitor.owner,
  };
}

/// Backend'in `SessionResponse` cevabı.
Map<String, dynamic> sessionJson(Visitor visitor) => {
  'token': TestApp.sessionToken,
  'account': accountJson(visitor),
};
