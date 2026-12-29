import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../providers/session_provider.dart';
import '../../screens/placeholder_screen.dart';
import '../../widgets/app_shell.dart';
import 'app_routes.dart';
import 'screen_builders.dart';

/// Ekran adreslerini açar.
///
/// Yönlendirici yalnız o anki kişiye açık adresleri tanır. Kapalı veya
/// tanınmayan adres, kişinin ilk ekranını açar.
class AppRouter {
  AppRouter(this._session, {Map<String, GoRouterWidgetBuilder>? screens})
    : _screens = screens ?? screenBuilders,
      _visitor = Visitor.of(_session.user) {
    _session.addListener(_onSessionChanged);
  }

  final SessionProvider _session;
  final Map<String, GoRouterWidgetBuilder> _screens;
  final _rootNavigator = GlobalKey<NavigatorState>();

  Visitor _visitor;
  late final _routing = ValueNotifier(_buildRouting());

  late final router = GoRouter.routingConfig(
    navigatorKey: _rootNavigator,
    initialLocation: _visitor.home,
    routingConfig: _routing,
    onException: (_, _, router) => router.go(_visitor.home),
  );

  /// Alt menü dışından bir ayrıntı açar: geri basınca ilk ekran görünür.
  void openFromHome(String location) {
    router.go(_visitor.home);
    final screen = _screenAt(location);
    if (screen == null || screen.path == _visitor.home) return;
    if (screen.inMenu) {
      router.go(location);
    } else {
      router.push(location);
    }
  }

  void dispose() {
    _session.removeListener(_onSessionChanged);
    router.dispose();
    _routing.dispose();
  }

  void _onSessionChanged() {
    final visitor = Visitor.of(_session.user);
    final returnTo = _session.takeReturnTo();
    if (visitor == _visitor) return;
    _visitor = visitor;
    // Rotalar yenilenince açık ekranların ve pencerelerin hepsi kapanır; sonraki
    // kişi öncekinin filtresini veya verisini görmez.
    _routing.value = _buildRouting();
    openFromHome(returnTo ?? visitor.home);
  }

  RoutingConfig _buildRouting() {
    final openScreens = AppScreen.values.where((screen) => screen.visitors.contains(_visitor));
    return RoutingConfig(
      routes: [
        for (final screen in openScreens)
          if (!screen.inMenu) _route(screen, parentNavigatorKey: _rootNavigator),
        StatefulShellRoute.indexedStack(
          builder: (_, state, shell) =>
              AppShell(visitor: _visitor, currentPath: state.uri.path, child: shell),
          branches: [
            for (final screen in openScreens)
              if (screen.inMenu) StatefulShellBranch(routes: [_route(screen)]),
          ],
        ),
      ],
    );
  }

  GoRoute _route(AppScreen screen, {GlobalKey<NavigatorState>? parentNavigatorKey}) => GoRoute(
    path: screen.path,
    parentNavigatorKey: parentNavigatorKey,
    builder: _screens[screen.path] ?? (_, _) => PlaceholderScreen(screen.name),
  );

  /// Adresin ekranı; kişiye kapalıysa veya tanınmıyorsa `null`.
  AppScreen? _screenAt(String location) {
    final path = router.configuration.findMatch(Uri.parse(location)).fullPath;
    return AppScreen.values.where((screen) => screen.path == path).firstOrNull;
  }
}
