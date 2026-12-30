import '../core/errors/app_error.dart';

/// Aramadaki veya favorilerdeki saha; backend'in `PitchCardResponse` cevabı.
class PitchCardData {
  const PitchCardData({
    required this.id,
    required this.businessName,
    required this.name,
    required this.districtName,
    required this.coverPhotoId,
    required this.averageRating,
    required this.reviewCount,
    required this.lowestPrice,
    required this.highestPrice,
    required this.slotPrice,
    required this.visible,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchCardData.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'businessName': final String businessName,
      'name': final String name,
      'districtName': final String districtName,
      'coverPhotoId': final int? coverPhotoId,
      'averageRating': final num? averageRating,
      'reviewCount': final int reviewCount,
      'lowestPrice': final num? lowestPrice,
      'highestPrice': final num? highestPrice,
      'slotPrice': final num? slotPrice,
      'visible': final bool visible,
    }) {
      return PitchCardData(
        id: id,
        businessName: businessName,
        name: name,
        districtName: districtName,
        coverPhotoId: coverPhotoId,
        averageRating: averageRating,
        reviewCount: reviewCount,
        lowestPrice: lowestPrice,
        highestPrice: highestPrice,
        slotPrice: slotPrice,
        visible: visible,
      );
    }
    throw const ServerError();
  }

  final int id;
  final String businessName;
  final String name;
  final String districtName;
  final int? coverPhotoId;

  /// Yorum yoksa `null`.
  final num? averageRating;
  final int reviewCount;

  /// Sahanın en düşük ve en yüksek fiyatı; görünmeyen sahada `null`.
  final num? lowestPrice;
  final num? highestPrice;

  /// Filtredeki saatin fiyatı; tarih ve saat seçilmediyse `null`.
  final num? slotPrice;

  /// Saha oyunculara görünüyor mu; yalnız favorilerde `false` olabilir (FR-24).
  final bool visible;
}
