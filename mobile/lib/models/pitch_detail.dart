import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';
import 'pitch_status.dart';

/// Saha formunun değerleri; yazıların baştaki ve sondaki boşluğu atılır.
@immutable
class PitchInfo {
  PitchInfo({
    required String name,
    required String description,
    required this.covered,
    required this.playersPerSide,
    required this.hasShower,
    required this.hasParking,
  }) : name = name.trim(),
       description = description.trim();

  /// Yeni saha formunun ilk hâli.
  static final initial = PitchInfo(
    name: '',
    description: '',
    covered: true,
    playersPerSide: null,
    hasShower: false,
    hasParking: false,
  );

  final String name;

  /// Yazılmadıysa boştur.
  final String description;
  final bool covered;

  /// Seçilmediyse `null`.
  final int? playersPerSide;
  final bool hasShower;
  final bool hasParking;

  (String, String, bool, int?, bool, bool) get _fields =>
      (name, description, covered, playersPerSide, hasShower, hasParking);

  @override
  bool operator ==(Object other) => other is PitchInfo && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// Sahanın dört fiyatı ve akşamın başlangıcı; birlikte kaydedilir (FR-17).
@immutable
class PitchPrices {
  const PitchPrices({
    required this.weekdayDay,
    required this.weekdayEvening,
    required this.weekendDay,
    required this.weekendEvening,
    required this.eveningStartHour,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchPrices.fromJson(dynamic json) => switch (json) {
    {
      'weekdayDay': final num weekdayDay,
      'weekdayEvening': final num weekdayEvening,
      'weekendDay': final num weekendDay,
      'weekendEvening': final num weekendEvening,
      'eveningStartHour': final int eveningStartHour,
    } =>
      PitchPrices(
        weekdayDay: weekdayDay,
        weekdayEvening: weekdayEvening,
        weekendDay: weekendDay,
        weekendEvening: weekendEvening,
        eveningStartHour: eveningStartHour,
      ),
    _ => throw const ServerError(),
  };

  final num weekdayDay;
  final num weekdayEvening;
  final num weekendDay;
  final num weekendEvening;
  final int eveningStartHour;

  (num, num, num, num, int) get _fields =>
      (weekdayDay, weekdayEvening, weekendDay, weekendEvening, eveningStartHour);

  @override
  bool operator ==(Object other) => other is PitchPrices && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// Saha düzenle'nin verisi; backend'in `PitchDetailResponse` cevabı.
class PitchDetail {
  const PitchDetail({
    required this.id,
    required this.info,
    required this.status,
    required this.hoursMissing,
    required this.pricesMissing,
    required this.prices,
    required this.photoIds,
    required this.averageRating,
    required this.reviewCount,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PitchDetail.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'description': final String? description,
      'covered': final bool covered,
      'playersPerSide': final int playersPerSide,
      'hasShower': final bool hasShower,
      'hasParking': final bool hasParking,
      'status': final String code,
      'hoursMissing': final bool hoursMissing,
      'pricesMissing': final bool pricesMissing,
      'prices': final Object? prices,
      'photoIds': final List<dynamic> photoIds,
      'averageRating': final num? averageRating,
      'reviewCount': final int reviewCount,
    }) {
      if (PitchStatus.byCode[code] case final status?) {
        return PitchDetail(
          id: id,
          info: PitchInfo(
            name: name,
            description: description ?? '',
            covered: covered,
            playersPerSide: playersPerSide,
            hasShower: hasShower,
            hasParking: hasParking,
          ),
          status: status,
          hoursMissing: hoursMissing,
          pricesMissing: pricesMissing,
          prices: prices == null ? null : PitchPrices.fromJson(prices),
          photoIds: readPhotoIds(photoIds),
          averageRating: averageRating,
          reviewCount: reviewCount,
        );
      }
    }
    throw const ServerError();
  }

  /// Fotoğraf işlemlerinin de cevabı olan kimlikler; beklenmeyen veride
  /// [ServerError] fırlatır.
  static List<int> readPhotoIds(dynamic json) {
    if (json is! List || json.any((id) => id is! int)) throw const ServerError();
    return json.cast();
  }

  final int id;
  final PitchInfo info;
  final PitchStatus status;
  final bool hoursMissing;
  final bool pricesMissing;

  /// Fiyatlardan biri veya akşamın başlangıcı eksikse `null`.
  final PitchPrices? prices;

  /// Gösterilme sırasıyla; ilki kapaktır.
  final List<int> photoIds;

  /// Yorumu olmayan sahada `null`.
  final num? averageRating;
  final int reviewCount;

  PitchDetail withPhotos(List<int> photoIds) => PitchDetail(
    id: id,
    info: info,
    status: status,
    hoursMissing: hoursMissing,
    pricesMissing: pricesMissing,
    prices: prices,
    photoIds: photoIds,
    averageRating: averageRating,
    reviewCount: reviewCount,
  );
}
