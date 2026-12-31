import 'package:go_router/go_router.dart';

import '../../models/booking_detail.dart';
import '../../models/json_time.dart';
import '../../models/slot_hold.dart';
import '../../screens/account/account_screen.dart';
import '../../screens/account/invitation_screen.dart';
import '../../screens/account/login_screen.dart';
import '../../screens/account/password_reset_screen.dart';
import '../../screens/account/register_screen.dart';
import '../../screens/ads/ad_detail_screen.dart';
import '../../screens/ads/ads_screen.dart';
import '../../screens/ads/new_ad_screen.dart';
import '../../screens/bookings/booking_detail_screen.dart';
import '../../screens/bookings/bookings_screen.dart';
import '../../screens/business/business_screen.dart';
import '../../screens/business/businesses_screen.dart';
import '../../screens/business/staff_screen.dart';
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/complaints/complaints_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/payment/payment_screen.dart';
import '../../screens/pitch/new_pitch_screen.dart';
import '../../screens/pitch/pitch_edit_screen.dart';
import '../../screens/pitch/pitches_screen.dart';
import '../../screens/pitch_page/pitch_page_screen.dart';
import '../../screens/reports/reports_screen.dart';
import '../../screens/reviews/pitch_reviews_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/users/users_screen.dart';
import 'app_routes.dart';

/// `AppScreen` adresi → ekran. Burada olmayan adres geçici ekran açar.
final screenBuilders = <String, GoRouterWidgetBuilder>{
  AppRoutes.login: (_, state) => LoginScreen(returnTo: _returnTo(state)),
  AppRoutes.register: (_, state) => RegisterScreen(returnTo: _returnTo(state)),
  AppRoutes.passwordReset: (_, _) => const PasswordResetScreen(),
  AppRoutes.invitation: (_, _) => const InvitationScreen(),
  AppRoutes.pitches: (_, _) => const SearchScreen(),
  r'/pitches/:pitchId(\d+)': (_, state) => _pitchPage(state),
  r'/pitches/:pitchId(\d+)/reviews': (_, state) =>
      PitchReviewsScreen(int.parse(state.pathParameters['pitchId']!)),
  AppRoutes.bookings: (_, _) => const BookingsScreen(),
  r'/bookings/:bookingId(\d+)': (_, state) =>
      BookingDetailScreen(int.parse(state.pathParameters['bookingId']!)),
  r'/bookings/:bookingId(\d+)/payment': (_, state) => switch (state.extra) {
    final SlotHold hold => PaymentScreen(hold),
    _ => const PaymentLost(),
  },
  r'/bookings/:bookingId(\d+)/new-ad': (_, state) => switch (state.extra) {
    final BookingDetail booking => NewAdScreen(booking),
    _ => const NewAdLost(),
  },
  AppRoutes.ads: (_, _) => const AdsScreen(),
  r'/ads/:adId(\d+)': (_, state) => AdDetailScreen(int.parse(state.pathParameters['adId']!)),
  AppRoutes.notifications: (_, _) => const NotificationsScreen(),
  AppRoutes.account: (_, _) => const AccountScreen(),
  AppRoutes.business: (_, _) => const BusinessScreen(approved: false),
  AppRoutes.accountBusiness: (_, _) => const BusinessScreen(approved: true),
  AppRoutes.employees: (_, _) => const StaffScreen(),
  AppRoutes.businesses: (_, _) => const BusinessesScreen(),
  AppRoutes.users: (_, _) => const UsersScreen(),
  AppRoutes.complaints: (_, _) => const ComplaintsScreen(),
  AppRoutes.calendar: (_, _) => const CalendarScreen(),
  r'/businesses/:businessId(\d+)/calendar': (_, state) =>
      CalendarScreen(businessId: int.parse(state.pathParameters['businessId']!)),
  AppRoutes.reports: (_, _) => const ReportsScreen(),
  AppRoutes.myPitches: (_, _) => const PitchesScreen(),
  AppRoutes.newPitch: (_, _) => const NewPitchScreen(),
  r'/my-pitches/:pitchId(\d+)': (_, state) => PitchEditScreen(
    int.parse(state.pathParameters['pitchId']!),
    tab: state.uri.queryParameters['tab'],
  ),
};

String? _returnTo(GoRouterState state) => state.uri.queryParameters['returnTo'];

/// Gün bozuksa veya yoksa saat de yok sayılır, bugün açılır.
PitchPageScreen _pitchPage(GoRouterState state) {
  final date = _dateOf(state.uri.queryParameters['date']);
  return PitchPageScreen(
    int.parse(state.pathParameters['pitchId']!),
    date: date,
    hour: date == null ? null : int.tryParse(state.uri.queryParameters['hour'] ?? ''),
  );
}

/// "2026-12-26"; takvimde olmayan günde `null`.
DateTime? _dateOf(String? text) {
  final date = DateTime.tryParse('${text}T00:00:00Z');
  return date != null && writeDate(date) == text ? date : null;
}
