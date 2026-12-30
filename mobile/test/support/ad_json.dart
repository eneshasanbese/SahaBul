/// Backend'in ilan ve katılma isteği cevapları; [changes] örnekteki alanların yerini alır.
library;

/// `AdCardResponse`: 29 Aralık 2026 salı 20:00.
Map<String, dynamic> adCardJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'status': 'OPEN',
  'businessName': 'İşletme $id',
  'pitchName': 'A Sahası',
  'districtName': 'Kadıköy',
  'startsAt': '2026-12-29T17:00:00Z',
  'pendingRequestCount': null,
  'positions': [adPositionJson()],
  ...changes,
};

Map<String, dynamic> adPositionJson([Map<String, dynamic> changes = const {}]) => {
  'id': 21,
  'position': 'FORWARD',
  'level': 'ADVANCED',
  'neededCount': 2,
  'openCount': 2,
  'feePerPerson': 150,
  ...changes,
};

/// `JoinRequestCardResponse`; ilanın kimliği isteğinkinden 100 büyüktür.
Map<String, dynamic> joinRequestJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'adId': id + 100,
  'status': 'PENDING',
  'matchCancelled': false,
  'businessName': 'İşletme $id',
  'pitchName': 'A Sahası',
  'districtName': 'Kadıköy',
  'startsAt': '2026-12-29T17:00:00Z',
  'position': 'FORWARD',
  'level': 'ADVANCED',
  ...changes,
};
