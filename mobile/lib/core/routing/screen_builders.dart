import 'package:go_router/go_router.dart';

import '../../screens/account/account_screen.dart';
import '../../screens/account/login_screen.dart';
import '../../screens/account/password_reset_screen.dart';
import '../../screens/account/register_screen.dart';
import '../../screens/business/business_screen.dart';
import '../../screens/business/businesses_screen.dart';
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/pitch/new_pitch_screen.dart';
import '../../screens/pitch/pitch_edit_screen.dart';
import '../../screens/pitch/pitches_screen.dart';
import 'app_routes.dart';

/// `AppScreen` adresi → ekran. Burada olmayan adres geçici ekran açar.
final screenBuilders = <String, GoRouterWidgetBuilder>{
  AppRoutes.login: (_, state) => LoginScreen(returnTo: _returnTo(state)),
  AppRoutes.register: (_, state) => RegisterScreen(returnTo: _returnTo(state)),
  AppRoutes.passwordReset: (_, _) => const PasswordResetScreen(),
  AppRoutes.account: (_, _) => const AccountScreen(),
  AppRoutes.business: (_, _) => const BusinessScreen(approved: false),
  AppRoutes.accountBusiness: (_, _) => const BusinessScreen(approved: true),
  AppRoutes.businesses: (_, _) => const BusinessesScreen(),
  AppRoutes.calendar: (_, _) => const CalendarScreen(),
  r'/businesses/:businessId(\d+)/calendar': (_, state) =>
      CalendarScreen(businessId: int.parse(state.pathParameters['businessId']!)),
  AppRoutes.myPitches: (_, _) => const PitchesScreen(),
  AppRoutes.newPitch: (_, _) => const NewPitchScreen(),
  r'/my-pitches/:pitchId(\d+)': (_, state) => PitchEditScreen(
    int.parse(state.pathParameters['pitchId']!),
    tab: state.uri.queryParameters['tab'],
  ),
};

String? _returnTo(GoRouterState state) => state.uri.queryParameters['returnTo'];
