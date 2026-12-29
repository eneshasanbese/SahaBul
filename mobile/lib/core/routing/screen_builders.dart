import 'package:go_router/go_router.dart';

import '../../screens/account/account_screen.dart';
import '../../screens/account/login_screen.dart';
import '../../screens/account/password_reset_screen.dart';
import '../../screens/account/register_screen.dart';
import 'app_routes.dart';

/// `AppScreen` adresi → ekran. Burada olmayan adres geçici ekran açar.
final screenBuilders = <String, GoRouterWidgetBuilder>{
  AppRoutes.login: (_, state) => LoginScreen(returnTo: _returnTo(state)),
  AppRoutes.register: (_, state) => RegisterScreen(returnTo: _returnTo(state)),
  AppRoutes.passwordReset: (_, _) => const PasswordResetScreen(),
  AppRoutes.account: (_, _) => const AccountScreen(),
};

String? _returnTo(GoRouterState state) => state.uri.queryParameters['returnTo'];
