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

/// `AdDetailResponse`: başkasının ilanı, istek gönderilmemiş. Satırlar: 21 "Forvet · İyi"
/// 1 yer, 22 "Kaleci · Orta" ücretsiz 2 yer, 23 "Defans · Başlangıç" dolu.
Map<String, dynamic> adDetailJson([Map<String, dynamic> changes = const {}]) => {
  'id': 9,
  'own': false,
  'ownerName': 'Örnek Sahip',
  'status': 'OPEN',
  'closeReason': null,
  'businessName': 'Merkez Halı Saha',
  'pitchName': 'A Sahası',
  'districtName': 'Kadıköy',
  'provinceName': 'İstanbul',
  'startsAt': '2026-12-29T17:00:00Z',
  'note': null,
  'positions': adRows(),
  'lastHour': false,
  'started': false,
  'ended': false,
  'myRequest': null,
  'requests': null,
  'participants': null,
  'totalRequestCount': null,
  'complainable': true,
  'complained': false,
  ...changes,
};

/// Üç satırın boş yerleri.
List<Map<String, dynamic>> adRows([int forward = 1, int keeper = 2, int defender = 0]) => [
  adPositionJson({'openCount': forward}),
  adPositionJson({
    'id': 22,
    'position': 'GOALKEEPER',
    'level': 'INTERMEDIATE',
    'openCount': keeper,
    'feePerPerson': 0,
  }),
  adPositionJson({
    'id': 23,
    'position': 'DEFENDER',
    'level': 'BEGINNER',
    'neededCount': 1,
    'openCount': defender,
    'feePerPerson': 200,
  }),
];

/// İlan sahibinin gördüğü ilan; istek yoktur.
Map<String, dynamic> ownAdJson([Map<String, dynamic> changes = const {}]) => adDetailJson({
  'own': true,
  'requests': <Object>[],
  'participants': <Object>[],
  'totalRequestCount': 0,
  'complainable': false,
  ...changes,
});

/// [status] durumundaki isteği olan ilan; telefon yalnız kabul edilmiş istekte gelir.
Map<String, dynamic> requestedAdJson(
  String status, {
  Map<String, dynamic> request = const {},
  Map<String, dynamic> ad = const {},
}) => adDetailJson({
  'myRequest': {
    'id': 6,
    'positionId': 21,
    'status': status,
    'createdAt': '2026-12-24T10:07:31Z',
    'matchCancelled': false,
    'ownerPhone': status == 'ACCEPTED' ? '+905550000009' : null,
    ...request,
  },
  ...ad,
});

Map<String, dynamic> adRequestJson(int id, {int positionId = 21, String? name}) => {
  'id': id,
  'positionId': positionId,
  'playerName': name ?? 'Oyuncu $id',
};

Map<String, dynamic> adParticipantJson(int id, {int positionId = 21, String? name}) => {
  ...adRequestJson(id, positionId: positionId, name: name),
  'phone': '+90555000000$id',
};
