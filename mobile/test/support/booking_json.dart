/// Backend'in rezervasyon cevapları; [changes] örnekteki alanların yerini alır.
library;

/// `BookingCardResponse`; 24 ve 26'nın alanları da gelir.
Map<String, dynamic> bookingCardJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'businessName': 'İşletme $id',
  'pitchName': 'A Sahası',
  'districtName': 'Kadıköy',
  'startsAt': '2026-12-28T18:00:00Z',
  'price': 1500,
  'cancelledByRole': null,
  'rating': null,
  'reviewable': false,
  'adStatus': null,
  ...changes,
};

/// Oyuncunun gelecek rezervasyonu: 28 Aralık 2026 pazartesi 21:00.
Map<String, dynamic> playerBookingJson([Map<String, dynamic> changes = const {}]) => {
  'id': 40,
  'status': 'CONFIRMED',
  'source': 'APP',
  'startsAt': '2026-12-28T18:00:00Z',
  'price': 1500,
  'pitchId': 4,
  'businessName': 'Merkez Halı Saha',
  'pitchName': 'A Sahası',
  'districtName': 'Kadıköy',
  'provinceName': 'İstanbul',
  'address': 'Örnek Mah. 1. Sok. No: 1',
  'started': false,
  'ended': false,
  'cancellable': true,
  'customer': null,
  'cancellation': null,
  'refund': null,
  'review': null,
  'reviewable': false,
  'ad': null,
  'adAllowed': true,
  ...changes,
};

/// Oynanmış hâli.
Map<String, dynamic> pastBookingJson([Map<String, dynamic> changes = const {}]) =>
    playerBookingJson({
      'started': true,
      'ended': true,
      'cancellable': false,
      'adAllowed': false,
      ...changes,
    });

/// İptal edilmiş hâli. Türkiye'de 26 Aralık'ta iptal ve iade edilmiştir.
Map<String, dynamic> cancelledBookingJson({String role = 'EMPLOYEE', String? reason}) =>
    playerBookingJson({
      'status': 'CANCELLED',
      'cancellable': false,
      'adAllowed': false,
      'cancellation': cancellationJson(role: role, reason: reason),
      'refund': {'amount': 1500, 'refundedAt': '2026-12-26T18:51:46Z'},
    });

Map<String, dynamic> cancellationJson({
  required String role,
  String? name,
  String? reason,
  String at = '2026-12-26T18:51:46Z',
}) => {'cancelledAt': at, 'role': role, 'name': name, 'reason': reason};

/// Aynı rezervasyonun işletmeye ve yöneticiye giden cevabı.
Map<String, dynamic> staffBookingJson([Map<String, dynamic> changes = const {}]) =>
    playerBookingJson({'customer': customerJson, 'adAllowed': false, ...changes});

const customerJson = {'fullName': 'Örnek Müşteri', 'phone': '+905550000009', 'enteredByName': null};

/// Telefon rezervasyonu.
Map<String, dynamic> phoneBookingJson([Map<String, dynamic> changes = const {}]) =>
    staffBookingJson({
      'source': 'PHONE',
      'customer': {...customerJson, 'enteredByName': 'Örnek Çalışan'},
      ...changes,
    });
