/// Türkiye saatiyle [hour]'da başlayan saatin backend'deki zamanı.
String slotTime(int hour, {int day = 26}) =>
    '${DateTime.utc(2026, 12, day, hour - 3).toIso8601String().split('.').first}Z';

/// Backend'in `CalendarResponse` cevabı; sahaların kimliği 4'ten başlar.
Map<String, dynamic> calendarJson({
  bool ownerSuspended = false,
  List<String> pitches = const ['A Sahası', 'B Sahası'],
  String businessName = 'Örnek Halı Saha',
}) => {
  'businessName': businessName,
  'ownerSuspended': ownerSuspended,
  'pitches': [
    for (final (index, name) in pitches.indexed) {'id': 4 + index, 'name': name},
  ],
};

/// Bir saat; türünün doldurmadığı alanlar `null` gider.
Map<String, dynamic> slotJson(
  int hour,
  String type, {
  int day = 26,
  bool started = false,
  Map<String, dynamic> fields = const {},
}) => {
  'startsAt': slotTime(hour, day: day),
  'started': started,
  'type': type,
  'bookingId': null,
  'customerName': null,
  'price': null,
  'holdExpiresAt': null,
  'closureId': null,
  'closedByName': null,
  ...fields,
};

/// 00–02 ve 10–24 açık olan 26 Aralık; 18:00'den önceki saatler başlamıştır.
///
/// [changes], saatin yerine geçecek alanlardır. [price] `null` ise fiyat eksiktir.
List<Map<String, dynamic>> slotsJson({
  Map<int, Map<String, dynamic>> changes = const {},
  int? price = 1500,
}) => [
  for (final hour in [0, 1, for (var hour = 10; hour < 24; hour++) hour])
    {
      ...switch (hour) {
        10 => slotJson(
          hour,
          'APP',
          fields: {'bookingId': 80, 'customerName': 'Örnek Oyuncu', 'price': 900},
        ),
        11 => slotJson(hour, 'CLOSED', fields: {'closureId': 6, 'closedByName': 'Örnek Sahip'}),
        18 => slotJson(
          hour,
          'PHONE',
          fields: {'bookingId': 84, 'customerName': 'Örnek Müşteri', 'price': 1250.5},
        ),
        19 => slotJson(hour, 'HELD', fields: {'holdExpiresAt': '2026-12-26T15:07:00Z'}),
        22 => slotJson(hour, 'CLOSED', fields: {'closureId': 7, 'closedByName': 'Örnek Çalışan'}),
        _ => slotJson(hour, 'FREE', fields: {'price': price}),
      },
      'started': hour < 18,
      ...?changes[hour],
    },
];

/// Telefon rezervasyonuyla dolmuş saatin alanları.
Map<String, dynamic> phoneBookingFields(String customerName) => {
  'type': 'PHONE',
  'bookingId': 91,
  'customerName': customerName,
  'price': 1500,
};

/// Backend'in `CalendarDayResponse` cevabı.
Map<String, dynamic> calendarDayJson({
  String date = '2026-12-26',
  String today = '2026-12-26',
  bool published = true,
  bool hoursEntered = true,
  List<Map<String, dynamic>>? slots,
}) => {
  'date': date,
  'today': today,
  'published': published,
  'hoursEntered': hoursEntered,
  'slots': slots ?? slotsJson(),
};
