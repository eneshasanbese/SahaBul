/// Backend'in şikâyet cevapları; [changes] örnekteki alanların yerini alır.
library;

import 'ad_json.dart';
import 'review_json.dart';

/// `ComplaintCardResponse`: 22 Aralık 2026'da gelmiş, bekleyen yorum şikâyeti.
Map<String, dynamic> complaintJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'type': 'REVIEW',
  'reason': 'INSULT',
  'reporterName': 'Şikâyetçi $id',
  'createdAt': '2026-12-22T09:00:00Z',
  'result': null,
  'resolvedAt': null,
  'authorName': 'Yazan $id',
  'text': 'Metin $id',
  'businessName': 'Merkez Halı Saha',
  'startsAt': null,
  ...changes,
};

/// 24 Aralık'ta reddedilmiş veya içeriği kaldırılmış şikâyetin alanları.
Map<String, dynamic> resolvedAs(String result) => {
  'result': result,
  'resolvedAt': '2026-12-24T09:00:00Z',
};

/// `ComplaintDetailResponse`: bekleyen yorum şikâyeti.
Map<String, dynamic> complaintDetailJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'type': 'REVIEW',
  'reason': 'INSULT',
  'description': null,
  'reporterName': 'Şikâyetçi $id',
  'createdAt': '2026-12-22T09:00:00Z',
  'result': null,
  'resolvedAt': null,
  'businessName': 'Merkez Halı Saha',
  'pitchName': 'A Sahası',
  'review': reviewJson(12),
  'reply': null,
  'ad': null,
  'otherPendingCount': 0,
  'replyPendingCount': 0,
  ...changes,
};

/// Bekleyen cevap şikâyeti.
Map<String, dynamic> replyComplaintJson(int id, [Map<String, dynamic> changes = const {}]) =>
    complaintDetailJson(id, {
      'type': 'REPLY',
      'reply': replyJson(7, 'Teşekkür ederiz.', name: 'Merkez Halı Saha', business: true),
      ...changes,
    });

/// Bekleyen ilan şikâyeti; ilanın durumu [status], notu [note]'tur.
Map<String, dynamic> adComplaintJson(
  int id, {
  String status = 'OPEN',
  String? note,
  Map<String, dynamic> changes = const {},
}) => complaintDetailJson(id, {
  'type': 'AD',
  'review': null,
  'ad': {
    'ownerName': 'Örnek Sahip',
    'note': note,
    'card': adCardJson(9, {'status': status}),
  },
  ...changes,
});
