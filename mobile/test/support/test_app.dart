import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sahabul/app.dart';
import 'package:sahabul/core/routing/app_router.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/session_user.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/providers/session_provider.dart';
import 'package:sahabul/providers/theme_provider.dart';
import 'package:sahabul/services/api_client.dart';
import 'package:sahabul/services/secure_store.dart';

/// Sahte güvenli depoyla bütün uygulama. [screens] verilmezse bütün adresler
/// geçici ekran açar.
class TestApp {
  TestApp({
    Map<String, GoRouterWidgetBuilder> screens = const {},
    Map<String, String> stored = const {},
  }) {
    FlutterSecureStorage.setMockInitialValues({...stored});
    router = AppRouter(session, screens: screens);
  }

  static const sessionToken = 'test-anahtari';

  final store = const SecureStore();
  late final session = SessionProvider(store);
  late final theme = ThemeProvider(store);
  late final badges = MenuBadgeProvider(session);
  late final AppRouter router;
  late final api = ApiClient(
    baseUrl: 'http://test',
    token: () => session.token,
    onExpired: session.expire,
  );

  String get location => router.router.state.uri.toString();
  bool get canPop => router.router.canPop();

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      SahaBulApp(api: api, session: session, theme: theme, badges: badges, router: router),
    );
    await tester.pumpAndSettle();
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

  /// Telefonun geri tuşu.
  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }
}

SessionUser sessionUserOf(Visitor visitor) => switch (visitor) {
  Visitor.guest => throw ArgumentError('Girişsiz kişinin oturumu yoktur'),
  Visitor.player => const SessionUser(role: UserRole.player),
  Visitor.pendingOwner => const SessionUser(role: UserRole.owner),
  Visitor.owner => const SessionUser(role: UserRole.owner, businessApproved: true),
  Visitor.employee => const SessionUser(role: UserRole.employee),
  Visitor.admin => const SessionUser(role: UserRole.admin),
};
