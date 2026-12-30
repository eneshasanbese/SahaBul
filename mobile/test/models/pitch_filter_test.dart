import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/hour_options.dart';
import 'package:sahabul/models/pitch_filter.dart';

const _istanbul = (id: 34, name: 'İstanbul');
const _kadikoy = (id: 444, name: 'Kadıköy');
final _saturday = DateTime.utc(2026, 12, 26);

final _full = PitchFilter(
  province: _istanbul,
  district: _kadikoy,
  date: _saturday,
  hour: 21,
  minPrice: 900,
  maxPrice: 1600.5,
  minRating: 4,
);

const _fullQuery = {
  'provinceId': 34,
  'districtId': 444,
  'date': '2026-12-26',
  'hour': 21,
  'minPrice': 900,
  'maxPrice': 1600.5,
  'minRating': 4,
};

Map<String, dynamic> _without(List<String> keys) => {
  for (final MapEntry(:key, :value) in _fullQuery.entries)
    if (!keys.contains(key)) key: value,
};

List<String> _texts(PitchFilter filter) => [for (final chip in filter.chips) chip.text];

void main() {
  group('FR-22: filtre', () {
    test('parametreler backend\'deki gibidir; seçilmeyen gönderilmez', () {
      expect(_full.query, _fullQuery);
      expect(const PitchFilter().query, isEmpty);
      expect(const PitchFilter().chips, isEmpty);
    });

    test('filtre başına bir etiket vardır', () {
      expect(_texts(_full), [
        'İstanbul, Kadıköy',
        'Cmt 26 Ara, 21:00',
        '900–1.600,50 TL',
        '4 ve üstü',
      ]);
      expect(_texts(const PitchFilter(province: _istanbul, minRating: 3)), [
        'İstanbul',
        '3 ve üstü',
      ]);
    });

    test('fiyat etiketi yalnız en az, yalnız en çok, ikisi ve ikisi aynıyken', () {
      expect(_texts(const PitchFilter(minPrice: 900)), ['En az 900 TL']);
      expect(_texts(const PitchFilter(maxPrice: 1600)), ['En çok 1.600 TL']);
      expect(_texts(const PitchFilter(minPrice: 900, maxPrice: 1600)), ['900–1.600 TL']);
      expect(_texts(const PitchFilter(minPrice: 900, maxPrice: 900)), ['900 TL']);
      expect(_texts(const PitchFilter(minPrice: 1250.5)), ['En az 1.250,50 TL']);
    });

    test('etiket kalkınca yalnız o filtre kalkar; il ile tarih ve saat de kalkar', () {
      final [place, time, price, rating] = [for (final chip in _full.chips) chip.rest.query];
      expect(place, _without(['provinceId', 'districtId', 'date', 'hour']));
      expect(time, _without(['date', 'hour']));
      expect(price, _without(['minPrice', 'maxPrice']));
      expect(rating, _without(['minRating']));
    });
  });

  group('FR-22: seçilebilir günler ve saatler', () {
    /// Türkiye'de 26 Aralık 2026 cumartesi, saat [hour]:[minute].
    void setTime(int hour, int minute) {
      Countdown.now = () => DateTime.utc(2026, 12, 26, hour - 3, minute);
      addTearDown(() => Countdown.now = DateTime.now);
    }

    test('bugünün yalnız başlamamış saatleri seçilir', () {
      setTime(14, 30);
      expect(HourOptions.hours(_saturday), [15, 16, 17, 18, 19, 20, 21, 22, 23]);
      expect(HourOptions.hours(DateTime.utc(2026, 12, 27)), hasLength(24));
      expect(HourOptions.hours(DateTime.utc(2026, 12, 25)), isEmpty);
      final days = HourOptions.days();
      expect(days, hasLength(15));
      expect((days.first, days.last), (_saturday, DateTime.utc(2027, 1, 9)));
    });

    test('bugünün saati kalmadıysa liste yarından başlar', () {
      setTime(23, 10);
      final days = HourOptions.days();
      expect((days.first, days.last), (DateTime.utc(2026, 12, 27), DateTime.utc(2027, 1, 9)));
      setTime(22, 59);
      expect(HourOptions.days().first, _saturday);
    });

    test('tam başladığı anda saat başlamış sayılır', () {
      setTime(21, 0);
      expect(HourOptions.started(_saturday, 21), isTrue);
      expect(HourOptions.started(_saturday, 22), isFalse);
    });
  });
}
