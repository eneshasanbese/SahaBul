import '../core/formats.dart';
import 'ad.dart';
import 'json_time.dart';
import 'province.dart';

/// Seçili filtrenin etiketi; [rest], etiket kalkınca kalan filtredir.
typedef AdFilterChip = ({String text, AdFilter rest});

/// İlan aramanın filtresi (FR-50). Seçilmeyen değer `null`'dır.
class AdFilter {
  const AdFilter({this.province, this.district, this.date, this.position, this.level});

  final Place? province;
  final Place? district;
  final DateTime? date;
  final PlayerPosition? position;
  final PlayerLevel? level;

  /// Backend'in arama parametreleri.
  Map<String, dynamic> get query => {
    'provinceId': ?province?.id,
    'districtId': ?district?.id,
    if (date case final date?) 'date': writeDate(date),
    'position': ?position?.code,
    'level': ?level?.code,
  };

  List<AdFilterChip> get chips => [
    if (province case final province?)
      (
        text: [province.name, ?district?.name].join(', '),
        rest: AdFilter(date: date, position: position, level: level),
      ),
    if (date case final date?)
      (
        text: Formats.shortDate(date),
        rest: AdFilter(province: province, district: district, position: position, level: level),
      ),
    if (position case final position?)
      (
        text: position.label,
        rest: AdFilter(province: province, district: district, date: date, level: level),
      ),
    if (level case final level?)
      (
        text: level.label,
        rest: AdFilter(province: province, district: district, date: date, position: position),
      ),
  ];
}
