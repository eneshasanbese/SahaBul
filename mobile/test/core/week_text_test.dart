import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/week_text.dart';
import 'package:sahabul/models/working_hours.dart';

import '../support/working_hours_json.dart';

void main() {
  WorkingHours read(Map<String, dynamic> json) => WorkingHours.fromJson(json);
  Week week([Map<int, (int, int)?> changes = const {}]) =>
      read(workingHoursJson(current: weekJson(changes))).current!;
  List<String> changes(Map<String, dynamic> json) => [
    for (final change in WeekText.changes(read(json))) change.text,
  ];

  test('saat aralığı ve kapalı gün', () {
    expect(WeekText.hours(const DayHours(10, 2)), '10:00–02:00');
    expect(WeekText.hours(const DayHours(0, 0)), '00:00–00:00');
    expect(WeekText.hours(const DayHours.closed()), 'Kapalı');
  });

  group('FR-16: değişiklik yazısı', () {
    for (final (description, days, text) in <(String, Map<int, (int, int)?>, String)>[
      (
        'art arda dört gün ve kapalı gün',
        {1: (16, 0), 2: (16, 0), 3: (16, 0), 4: (16, 0), 7: null},
        'pazartesi–perşembe 16:00–00:00, pazar kapalı',
      ),
      ('tek gün', {5: (12, 2)}, 'cuma 12:00–02:00'),
      ('kapalı iki gün', {6: null, 7: null}, 'cumartesi–pazar kapalı'),
      ('yan yana farklı saatler', {2: (9, 1), 3: (8, 1)}, 'salı 09:00–01:00, çarşamba 08:00–01:00'),
      (
        'araya giren değişmeyen gün',
        {1: (16, 0), 3: (16, 0), 4: (16, 0), 5: (16, 0), 6: (16, 0), 7: (16, 0)},
        'pazartesi 16:00–00:00, çarşamba–pazar 16:00–00:00',
      ),
    ]) {
      test(description, () {
        expect(changes(workingHoursJson(upcoming: {'2027-01-01': weekJson(days)})), [text]);
      });
    }

    test('bugün geçerli saat yokken yedi gün de yazılır', () {
      expect(
        changes({
          ...workingHoursJson(upcoming: {'2027-01-01': weekJson()}),
          'current': null,
        }),
        ['pazartesi–pazar 10:00–02:00'],
      );
    });

    test('her değişiklik bir öncekiyle karşılaştırılır', () {
      final hours = read(
        workingHoursJson(
          upcoming: {
            '2027-01-01': weekJson({5: (12, 2)}),
            '2027-01-15': weekJson({5: (12, 2)}),
            '2027-02-01': weekJson(),
          },
        ),
      );
      expect(WeekText.changes(hours), [
        (from: DateTime.utc(2027), text: 'cuma 12:00–02:00'),
        (from: DateTime.utc(2027, 2), text: 'cuma 10:00–02:00'),
      ]);
    });
  });

  test('gün penceresinin yardım yazısı', () {
    expect(WeekText.closing(5, const DayHours(10, 2)), 'Kapanış ertesi gün, cumartesi 02:00.');
    expect(WeekText.closing(7, const DayHours(10, 0)), 'Kapanış ertesi gün, pazartesi 00:00.');
    expect(WeekText.closing(1, const DayHours(20, 11)), 'Kapanış ertesi gün, salı 11:00.');
    expect(WeekText.closing(1, const DayHours(6, 6)), '24 saat açık.');
    expect(WeekText.closing(1, const DayHours(0, 0)), '24 saat açık.');
    expect(WeekText.closing(1, const DayHours(9, 22)), isNull);
    expect(WeekText.closing(1, const DayHours.closed()), isNull);
  });

  test('FR-16: ertesi güne taşan kapanışın yazısı', () {
    expect(
      WeekText.overlap(5, week({5: (12, 11)})),
      "Cuma, cumartesi 11:00'de kapanıyor ama cumartesi 10:00'da açılıyor.",
    );
    expect(
      WeekText.overlap(7, week({1: (3, 0), 7: (10, 4)})),
      "Pazar, pazartesi 04:00'te kapanıyor ama pazartesi 03:00'te açılıyor.",
    );
  });

  group('cevap', () {
    test('verilen günde geçerli saatler', () {
      final hours = read(
        workingHoursJson(
          upcoming: {
            '2027-01-01': weekJson({5: (12, 2)}),
            '2027-01-20': weekJson({5: null}),
          },
        ),
      );
      DayHours friday(DateTime? date) => hours.at(date)![5]!;
      expect(friday(null), const DayHours(10, 2));
      expect(friday(DateTime.utc(2026, 12, 31)), const DayHours(10, 2));
      expect(friday(DateTime.utc(2027)), const DayHours(12, 2));
      expect(friday(DateTime.utc(2027, 1, 19)), const DayHours(12, 2));
      expect(friday(DateTime.utc(2027, 1, 20)), const DayHours.closed());
      expect(read(noHoursJson).at(DateTime.utc(2027)), isNull);
    });

    test('günler karışık gelse de pazartesiden başlar', () {
      final hours = read(workingHoursJson(current: weekJson().reversed.toList()));
      expect(hours.current!.keys, [1, 2, 3, 4, 5, 6, 7]);
    });

    test('beklenmeyen veri sunucu hatasıdır', () {
      for (final json in [
        null,
        <String, dynamic>{},
        {'current': null},
        {'current': weekJson().take(6).toList(), 'upcoming': <Object>[]},
        {
          'current': null,
          'upcoming': [
            {'validFrom': 'yarın', 'days': weekJson()},
          ],
        },
        {
          'current': null,
          'upcoming': [
            {'days': weekJson()},
          ],
        },
      ]) {
        expect(() => WorkingHours.fromJson(json), throwsA(isA<ServerError>()), reason: '$json');
      }
    });
  });
}
