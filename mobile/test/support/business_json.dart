/// Backend'in işletme cevapları; [changes] örnekteki alanların yerini alır.
library;

/// `BusinessResponse`.
Map<String, dynamic> businessJson(String status, [Map<String, dynamic> changes = const {}]) => {
  'status': status,
  'name': 'Merkez Halı Saha',
  'phone': '+902160000000',
  'provinceId': 34,
  'provinceName': 'İstanbul',
  'districtId': 444,
  'districtName': 'Kadıköy',
  'address': 'Örnek Mah. 1. Sok. No: 1',
  'taxNumber': '1234567890',
  'rejectionReason': status == 'REJECTED' ? 'Açık adres eksik.' : null,
  ...changes,
};

/// `BusinessSummaryResponse`.
Map<String, dynamic> businessSummaryJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'name': 'İşletme $id',
  'districtName': 'Kadıköy',
  'provinceName': 'İstanbul',
  'ownerName': 'Örnek Sahip',
  'ownerSuspended': false,
  'pitchCount': 4,
  'submittedAt': '2026-12-22T09:00:00Z',
  'decidedAt': null,
  ...changes,
};

/// `BusinessDetailResponse`; sahalar 10. prompt'takilerdir.
Map<String, dynamic> businessDetailJson(
  int id,
  String status, [
  Map<String, dynamic> changes = const {},
]) => {
  'id': id,
  'name': 'İşletme $id',
  'status': status,
  'ownerName': 'Örnek Sahip',
  'ownerEmail': 'sahip@example.com',
  'phone': '+902160000000',
  'districtName': 'Kadıköy',
  'provinceName': 'İstanbul',
  'address': 'Örnek Mah. 1. Sok. No: 1',
  'taxNumber': '1234567890',
  'rejectionReason': status == 'REJECTED' ? 'Açık adres eksik.' : null,
  'submittedAt': '2026-12-22T09:00:00Z',
  'decidedAt': status == 'PENDING' ? null : '2026-12-23T09:00:00Z',
  'pitches': <dynamic>[],
  ...changes,
};

/// `GET /api/provinces`.
const provincesJson = [
  {
    'id': 1,
    'name': 'Adana',
    'districts': [
      {'id': 1, 'name': 'Aladağ'},
      {'id': 2, 'name': 'Ceyhan'},
    ],
  },
  {
    'id': 34,
    'name': 'İstanbul',
    'districts': [
      {'id': 444, 'name': 'Kadıköy'},
      {'id': 445, 'name': 'Kâğıthane'},
    ],
  },
];

/// `PageResponse`.
Map<String, dynamic> pageJson(
  List<Map<String, dynamic>> items, {
  int page = 0,
  int? totalItems,
  bool hasNext = false,
}) => {
  'items': items,
  'page': page,
  'size': 20,
  'totalItems': totalItems ?? items.length,
  'hasNext': hasNext,
};
