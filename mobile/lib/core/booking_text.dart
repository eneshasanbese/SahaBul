import '../models/booking_detail.dart';
import '../models/session_user.dart';
import 'formats.dart';

/// Rezervasyonun ekranlarda ortak yazılan bilgileri (docs/05 Ekran 11 ve 12).
abstract final class BookingText {
  static const windowClosed = 'Maça 3 saatten az kaldığı için iptal edilemez.';
  static const matchStarted = 'Maç başladığı için iptal edilemez.';

  /// Oyuncunun gördüğü iptal eden; işletmede kimin iptal ettiği gösterilmez.
  static String canceller(UserRole role) => switch (role) {
    UserRole.player => 'Sen',
    UserRole.owner || UserRole.employee => 'İşletme',
    UserRole.admin => 'Yönetici',
  };

  /// "Cmt 26 Aralık".
  static String day(BookingDetail booking) => Formats.dayDate(Formats.turkey(booking.startsAt));

  /// "21:00–22:00".
  static String hours(BookingDetail booking) =>
      Formats.hourRange(Formats.turkey(booking.startsAt).hour);

  /// İptalin veya iadenin tarihi: "23 Aralık".
  static String date(DateTime time) => Formats.date(Formats.turkey(time), today: Formats.today());
}
