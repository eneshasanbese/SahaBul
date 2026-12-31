import 'business_json.dart';

/// Backend'in `ReviewResponse` cevabı: 20 Aralık 2026'da yazılmış, cevapsız yorum.
Map<String, dynamic> reviewJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'authorName': 'Oyuncu $id',
  'createdAt': '2026-12-20T09:00:00Z',
  'rating': 4,
  'comment': 'Yorum $id',
  'replies': <Object>[],
  'complainable': false,
  'complained': false,
  ...changes,
};

Map<String, dynamic> replyJson(
  int id,
  String text, {
  String name = 'Örnek Oyuncu',
  bool business = false,
  bool complainable = false,
  bool complained = false,
}) => {
  'id': id,
  'authorName': name,
  'businessReply': business,
  'createdAt': '2026-12-22T08:00:00Z',
  'text': text,
  'complainable': complainable,
  'complained': complained,
};

/// Backend'in `PitchReviewsResponse` cevabı.
Map<String, dynamic> pitchReviewsJson(
  List<Map<String, dynamic>> reviews, {
  int page = 0,
  bool hasNext = false,
  num? average = 4.6,
  int count = 38,
  String businessName = 'Merkez Halı Saha',
  String pitchName = 'A Sahası',
}) => {
  'businessName': businessName,
  'pitchName': pitchName,
  'averageRating': reviews.isEmpty ? null : average,
  'reviewCount': reviews.isEmpty ? 0 : count,
  'reviews': pageJson(
    reviews,
    page: page,
    hasNext: hasNext,
    totalItems: reviews.isEmpty ? 0 : count,
  ),
};
