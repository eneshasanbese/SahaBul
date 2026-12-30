import '../core/formats.dart';
import 'json_time.dart';
import 'province.dart';

/// Seçili filtrenin etiketi; [rest], etiket kalkınca kalan filtredir.
typedef PitchFilterChip = ({String text, PitchFilter rest});

/// Saha aramanın filtresi (FR-22). Seçilmeyen değer `null`'dır.
class PitchFilter {
  const PitchFilter({
    this.province,
    this.district,
    this.date,
    this.hour,
    this.minPrice,
    this.maxPrice,
    this.minRating,
  });

  final Place? province;
  final Place? district;

  /// [date] ve [hour] ya birlikte seçilidir ya da ikisi de seçili değildir.
  final DateTime? date;
  final int? hour;
  final num? minPrice;
  final num? maxPrice;
  final int? minRating;

  /// Backend'in arama parametreleri.
  Map<String, dynamic> get query => {
    'provinceId': ?province?.id,
    'districtId': ?district?.id,
    if (date case final date?) 'date': writeDate(date),
    'hour': ?hour,
    'minPrice': ?minPrice,
    'maxPrice': ?maxPrice,
    'minRating': ?minRating,
  };

  List<PitchFilterChip> get chips => [
    if (province case final province?)
      (
        text: [province.name, ?district?.name].join(', '),
        // Backend tarih ve saati il olmadan kabul etmez.
        rest: PitchFilter(minPrice: minPrice, maxPrice: maxPrice, minRating: minRating),
      ),
    if ((date, hour) case (final date?, final hour?))
      (
        text: '${Formats.shortDate(date)}, ${Formats.hour(hour)}',
        rest: PitchFilter(
          province: province,
          district: district,
          minPrice: minPrice,
          maxPrice: maxPrice,
          minRating: minRating,
        ),
      ),
    if (_priceText case final text?)
      (
        text: text,
        rest: PitchFilter(
          province: province,
          district: district,
          date: date,
          hour: hour,
          minRating: minRating,
        ),
      ),
    if (minRating case final minRating?)
      (
        text: '$minRating ve üstü',
        rest: PitchFilter(
          province: province,
          district: district,
          date: date,
          hour: hour,
          minPrice: minPrice,
          maxPrice: maxPrice,
        ),
      ),
  ];

  String? get _priceText => switch ((minPrice, maxPrice)) {
    (null, null) => null,
    (final lowest?, null) => 'En az ${Formats.money(lowest)}',
    (null, final highest?) => 'En çok ${Formats.money(highest)}',
    (final lowest?, final highest?) when lowest == highest => Formats.money(lowest),
    (final lowest?, final highest?) => Formats.moneyRange(lowest, highest),
  };
}
