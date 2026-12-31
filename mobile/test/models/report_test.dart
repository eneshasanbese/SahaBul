import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/report.dart';

import '../support/report_screen.dart';

void main() {
  test('FR-59, FR-60: cevap okunur', () {
    final report = Report.fromJson(reportJson());
    expect(report.pitches.map((pitch) => (pitch.id, pitch.name)), [
      (4, 'A Sahası'),
      (5, 'B Sahası'),
    ]);
    expect((report.openHours, report.bookedHours, report.closedHours), (339, 184, 4));
    expect(report.occupancyPercent, 54);
    expect((report.appBookings, report.appIncome), (107, 101650));
    expect((report.phoneBookings, report.phoneIncome), (77, 69300.5));
    expect(report.totalIncome, 170950.5);
    expect(report.occupancy.map((row) => row.hour), [0, 20]);
    expect(report.occupancy.first.percents, [null, null, null, null, 40, 41, 80]);
  });

  for (final field in reportJson().keys) {
    test('"$field" eksikse veya türü yanlışsa sunucu hatasıdır', () {
      expect(() => Report.fromJson(reportJson()..remove(field)), throwsA(isA<ServerError>()));
      expect(() => Report.fromJson(reportJson({field: 'x'})), throwsA(isA<ServerError>()));
    });
  }

  for (final (name, changes) in [
    (
      'adsız saha',
      {
        'pitches': [
          {'id': 4},
        ],
      },
    ),
    (
      'saatsiz satır',
      {
        'occupancy': [
          {
            'percents': [1, 2, 3, 4, 5, 6, 7],
          },
        ],
      },
    ),
    (
      'altı günlük satır',
      {
        'occupancy': [
          {
            'hour': 1,
            'percents': [1, 2, 3, 4, 5, 6],
          },
        ],
      },
    ),
    (
      'sayı olmayan yüzde',
      {
        'occupancy': [
          {
            'hour': 1,
            'percents': [1, 2, 3, 4, 5, 6, '7'],
          },
        ],
      },
    ),
  ]) {
    test('$name sunucu hatasıdır', () {
      expect(() => Report.fromJson(reportJson(changes)), throwsA(isA<ServerError>()));
    });
  }
}
