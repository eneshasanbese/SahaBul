import '../core/errors/app_error.dart';
import 'pitch_detail.dart';
import 'pitch_review.dart';

/// Saha sayfasının verisi; backend'in `PitchPageResponse` cevabı.
class PitchPage {
  const PitchPage({
    required this.id,
    required this.businessName,
    required this.name,
    required this.description,
    required this.covered,
    required this.playersPerSide,
    required this.hasShower,
    required this.hasParking,
    required this.address,
    required this.districtName,
    required this.provinceName,
    required this.prices,
    required this.photoIds,
    required this.averageRating,
    required this.reviewCount,
    required this.favorite,
    required this.latestReviews,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchPage.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'businessName': final String businessName,
      'name': final String name,
      'description': final String? description,
      'covered': final bool covered,
      'playersPerSide': final int playersPerSide,
      'hasShower': final bool hasShower,
      'hasParking': final bool hasParking,
      'address': final String address,
      'districtName': final String districtName,
      'provinceName': final String provinceName,
      'prices': final Object prices,
      'photoIds': final Object photoIds,
      'averageRating': final num? averageRating,
      'reviewCount': final int reviewCount,
      'favorite': final bool favorite,
      'latestReviews': final List<dynamic> latestReviews,
    } =>
      PitchPage(
        id: id,
        businessName: businessName,
        name: name,
        description: description ?? '',
        covered: covered,
        playersPerSide: playersPerSide,
        hasShower: hasShower,
        hasParking: hasParking,
        address: address,
        districtName: districtName,
        provinceName: provinceName,
        prices: PitchPrices.fromJson(prices),
        photoIds: PitchDetail.readPhotoIds(photoIds),
        averageRating: averageRating,
        reviewCount: reviewCount,
        favorite: favorite,
        latestReviews: [for (final review in latestReviews) PitchReview.fromJson(review)],
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final String businessName;
  final String name;

  /// Yazılmadıysa boştur.
  final String description;
  final bool covered;
  final int playersPerSide;
  final bool hasShower;
  final bool hasParking;
  final String address;
  final String districtName;
  final String provinceName;
  final PitchPrices prices;

  /// Gösterilme sırasıyla; ilki kapaktır.
  final List<int> photoIds;

  /// Yorum yoksa `null`.
  final num? averageRating;
  final int reviewCount;

  /// Girişsiz kişide her zaman `false`.
  final bool favorite;

  /// En yeni 2 yorum.
  final List<PitchReview> latestReviews;
}
