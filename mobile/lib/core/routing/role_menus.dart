import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_routes.dart';

class MenuItem {
  const MenuItem(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}

/// Alt menünün düğmeleri; kişinin türüne göre değişir (docs/05, Alt menü).
abstract final class RoleMenus {
  static const _pitches = MenuItem('Sahalar', LucideIcons.mapPin, AppRoutes.pitches);
  static const _calendar = MenuItem('Takvim', LucideIcons.calendar, AppRoutes.calendar);
  static const _myPitches = MenuItem('Sahalar', LucideIcons.landPlot, AppRoutes.myPitches);
  static const _notifications = MenuItem('Bildirimler', LucideIcons.bell, AppRoutes.notifications);
  static const _account = MenuItem('Hesabım', LucideIcons.user, AppRoutes.account);

  static List<MenuItem> of(Visitor visitor) => switch (visitor) {
    Visitor.guest => const [_pitches, MenuItem('Giriş yap', LucideIcons.logIn, AppRoutes.login)],
    Visitor.player => const [
      _pitches,
      MenuItem('Rezervasyon', LucideIcons.calendar, AppRoutes.bookings),
      MenuItem('İlanlar', LucideIcons.users, AppRoutes.ads),
      _notifications,
      _account,
    ],
    Visitor.pendingOwner => const [
      MenuItem('İşletmem', LucideIcons.store, AppRoutes.business),
      _notifications,
      _account,
    ],
    Visitor.owner => const [
      _calendar,
      _myPitches,
      MenuItem('Raporlar', LucideIcons.chartColumn, AppRoutes.reports),
      _notifications,
      _account,
    ],
    Visitor.employee => const [_calendar, _myPitches, _notifications, _account],
    Visitor.admin => const [
      MenuItem('İşletmeler', LucideIcons.store, AppRoutes.businesses),
      MenuItem('Kullanıcılar', LucideIcons.users, AppRoutes.users),
      MenuItem('Şikâyetler', LucideIcons.flag, AppRoutes.complaints),
      _account,
    ],
  };
}
