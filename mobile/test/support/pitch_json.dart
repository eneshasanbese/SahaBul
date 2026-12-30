/// Backend'in `PitchSummaryResponse` cevabı.
Map<String, dynamic> pitchSummaryJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'name': 'A Sahası',
  'covered': true,
  'playersPerSide': 7,
  'status': 'PUBLISHED',
  'coverPhotoId': 31,
  'averageRating': 4.7,
  'reviewCount': 38,
  ...changes,
};

/// Backend'in `PitchDetailResponse` cevabı.
Map<String, dynamic> pitchDetailJson([Map<String, dynamic> changes = const {}]) => {
  'id': 9,
  'name': 'A Sahası',
  'description': 'Sentetik çim.',
  'covered': true,
  'playersPerSide': 7,
  'hasShower': true,
  'hasParking': false,
  'status': 'PUBLISHED',
  'hoursMissing': false,
  'pricesMissing': false,
  'prices': null,
  'photoIds': [31, 28],
  'averageRating': 4.6,
  'reviewCount': 38,
  ...changes,
};

/// `PITCH_HAS_BOOKINGS` cevabındaki ödeme bekleyen saat ve telefon rezervasyonu.
const conflictsJson = [
  {
    'bookingId': 90,
    'status': 'HELD',
    'source': 'APP',
    'startsAt': '2026-12-28T17:00:00Z',
    'customerName': null,
    'price': 1500,
    'holdExpiresAt': '2026-12-26T15:07:00Z',
  },
  {
    'bookingId': 84,
    'status': 'CONFIRMED',
    'source': 'PHONE',
    'startsAt': '2026-12-28T18:00:00Z',
    'customerName': 'Örnek Müşteri',
    'price': 1500,
    'holdExpiresAt': null,
  },
];
