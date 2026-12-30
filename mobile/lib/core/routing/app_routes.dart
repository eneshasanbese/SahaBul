import '../../models/session_user.dart';

/// Ekranların adresleri. Ekranlarda adres metni yazılmaz, buradan alınır.
abstract final class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const passwordReset = '/password-reset';
  static const invitation = '/invitation';
  static const account = '/account';
  static const accountBusiness = '/account/business';
  static const employees = '/account/employees';
  static const notifications = '/notifications';
  static const pitches = '/pitches';
  static const bookings = '/bookings';
  static const ads = '/ads';
  static const business = '/business';
  static const calendar = '/calendar';
  static const myPitches = '/my-pitches';
  static const newPitch = '/my-pitches/new';
  static const reports = '/reports';
  static const businesses = '/businesses';
  static const users = '/users';
  static const complaints = '/complaints';

  /// [date] ve [hour] verilirse saha sayfası o saat seçili açılır.
  static String pitch(int id, {DateTime? date, int? hour}) => _withQuery('$pitches/$id', {
    if (date != null) 'date': date.toIso8601String().substring(0, 10),
    if (hour != null) 'hour': '$hour',
  });

  /// Girişten sonra [returnTo] adresi ilk ekranın üstünde açılır.
  static String loginThen(String? returnTo) => _withQuery(login, {'returnTo': ?returnTo});

  /// Kayıt tamamlanınca [returnTo] adresi ilk ekranın üstünde açılır.
  static String registerThen(String? returnTo) => _withQuery(register, {'returnTo': ?returnTo});

  static String pitchReviews(int pitchId) => '$pitches/$pitchId/reviews';
  static String booking(int id) => '$bookings/$id';
  static String payment(int bookingId) => '$bookings/$bookingId/payment';
  static String newAd(int bookingId) => '$bookings/$bookingId/new-ad';
  static String ad(int id) => '$ads/$id';

  /// [tab]: `info`, `hours` veya `prices`; verilmezse Bilgiler açılır.
  static String editPitch(int id, {String? tab}) => _withQuery('$myPitches/$id', {'tab': ?tab});
  static String businessCalendar(int businessId) => '$businesses/$businessId/calendar';

  static String _withQuery(String path, Map<String, String> query) =>
      query.isEmpty ? path : Uri(path: path, queryParameters: query).toString();
}

/// Uygulamayı kullanan kişinin türü ve ilk ekranı.
enum Visitor {
  guest(AppRoutes.login),
  player(AppRoutes.pitches),

  /// İşletmesi henüz onaylanmamış sahip.
  pendingOwner(AppRoutes.business),
  owner(AppRoutes.calendar),
  employee(AppRoutes.calendar),
  admin(AppRoutes.businesses);

  const Visitor(this.home);

  factory Visitor.of(SessionUser? user) => switch (user?.role) {
    null => guest,
    UserRole.player => player,
    UserRole.owner => user!.businessApproved ? owner : pendingOwner,
    UserRole.employee => employee,
    UserRole.admin => admin,
  };

  final String home;
}

/// Bir ekran adresi ve kime açık olduğu. Yönlendirme yalnız [values]'a bakar.
class AppScreen {
  const AppScreen._(this.number, this.name, this.path, this.visitors, {this.inMenu = false});

  /// docs/05'teki ekran numarası. Birden çok adresi olan ekran listede yinelenir.
  final int number;
  final String name;
  final String path;
  final Set<Visitor> visitors;

  /// Alt menüyle açılan ekran mı.
  final bool inMenu;

  static const _guest = Visitor.guest;
  static const _player = Visitor.player;
  static const _pendingOwner = Visitor.pendingOwner;
  static const _owner = Visitor.owner;
  static const _employee = Visitor.employee;
  static const _admin = Visitor.admin;

  static const values = [
    AppScreen._(1, 'Giriş', AppRoutes.login, {_guest}),
    AppScreen._(2, 'Kayıt', AppRoutes.register, {_guest}),
    AppScreen._(3, 'Parola sıfırlama', AppRoutes.passwordReset, {_guest}),
    AppScreen._(4, 'Daveti kabul et', AppRoutes.invitation, {_guest, _player}),
    AppScreen._(5, 'Hesabım', AppRoutes.account, {
      _player,
      _pendingOwner,
      _owner,
      _employee,
      _admin,
    }, inMenu: true),
    AppScreen._(6, 'Bildirimler', AppRoutes.notifications, {
      _player,
      _pendingOwner,
      _owner,
      _employee,
    }, inMenu: true),
    AppScreen._(7, 'Saha arama', AppRoutes.pitches, {_guest, _player}, inMenu: true),
    AppScreen._(8, 'Saha sayfası', r'/pitches/:pitchId(\d+)', {_guest, _player}),
    AppScreen._(9, 'Saha yorumları', r'/pitches/:pitchId(\d+)/reviews', {
      _guest,
      _player,
      _owner,
      _employee,
    }),
    AppScreen._(10, 'Ödeme', r'/bookings/:bookingId(\d+)/payment', {_player}),
    AppScreen._(11, 'Rezervasyonlarım', AppRoutes.bookings, {_player}, inMenu: true),
    AppScreen._(12, 'Rezervasyon ayrıntısı', r'/bookings/:bookingId(\d+)', {
      _player,
      _owner,
      _employee,
      _admin,
    }),
    AppScreen._(13, 'İlanlar', AppRoutes.ads, {_player}, inMenu: true),
    AppScreen._(14, 'İlan ayrıntısı', r'/ads/:adId(\d+)', {_player}),
    AppScreen._(15, 'İlan aç', r'/bookings/:bookingId(\d+)/new-ad', {_player}),
    AppScreen._(16, 'İşletmem', AppRoutes.business, {_pendingOwner}, inMenu: true),
    AppScreen._(16, 'İşletmem', AppRoutes.accountBusiness, {_owner}),
    AppScreen._(17, 'Takvim', AppRoutes.calendar, {_owner, _employee}, inMenu: true),
    AppScreen._(17, 'Takvim', r'/businesses/:businessId(\d+)/calendar', {_admin}),
    AppScreen._(18, 'Sahalar', AppRoutes.myPitches, {_owner, _employee}, inMenu: true),
    AppScreen._(19, 'Yeni saha', AppRoutes.newPitch, {_owner}),
    AppScreen._(19, 'Saha düzenle', r'/my-pitches/:pitchId(\d+)', {_owner, _employee}),
    AppScreen._(20, 'Çalışanlar', AppRoutes.employees, {_owner}),
    AppScreen._(21, 'Raporlar', AppRoutes.reports, {_owner}, inMenu: true),
    AppScreen._(22, 'İşletmeler', AppRoutes.businesses, {_admin}, inMenu: true),
    AppScreen._(23, 'Kullanıcılar', AppRoutes.users, {_admin}, inMenu: true),
    AppScreen._(24, 'Şikâyetler', AppRoutes.complaints, {_admin}, inMenu: true),
  ];
}
