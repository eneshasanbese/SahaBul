import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/day_range.dart';
import 'package:sahabul/models/report_period.dart';

DateTime _day(int year, int month, int day) => DateTime.utc(year, month, day);

void main() {
  /// 27 Aralık 2026 pazardır.
  final sunday = _day(2026, 12, 27);

  for (final (option, today, first, last) in [
    (PeriodOption.thisWeek, sunday, _day(2026, 12, 21), sunday),
    (PeriodOption.thisWeek, _day(2026, 12, 28), _day(2026, 12, 28), _day(2026, 12, 28)),
    (PeriodOption.thisWeek, _day(2027, 1, 1), _day(2026, 12, 28), _day(2027, 1, 1)),
    (PeriodOption.thisMonth, sunday, _day(2026, 12, 1), sunday),
    (PeriodOption.thisMonth, _day(2027, 1, 1), _day(2027, 1, 1), _day(2027, 1, 1)),
    (PeriodOption.lastMonth, sunday, _day(2026, 11, 1), _day(2026, 11, 30)),
    (PeriodOption.lastMonth, _day(2027, 1, 15), _day(2026, 12, 1), _day(2026, 12, 31)),
    (PeriodOption.lastMonth, _day(2027, 3, 31), _day(2027, 2, 1), _day(2027, 2, 28)),
    (PeriodOption.last30Days, sunday, _day(2026, 11, 28), sunday),
  ]) {
    test('FR-59: ${today.toIso8601String().split('T').first} günü "${option.label}"', () {
      expect(ReportPeriod(option).days(today), DayRange(first, last));
    });
  }

  test('FR-59: seçilmiş aralık bugünle değişmez', () {
    final range = DayRange(_day(2026, 12, 8), _day(2026, 12, 24));
    expect(ReportPeriod.custom(range).days(sunday), range);
    expect(ReportPeriod.custom(range).days(_day(2027, 2, 1)), range);
  });

  test('aynı seçenek ve aynı günler eşittir', () {
    ReportPeriod custom(int last) =>
        ReportPeriod.custom(DayRange(_day(2026, 12, 1), _day(2026, 12, last)));

    expect(custom(27), custom(27));
    expect(custom(27).hashCode, custom(27).hashCode);
    expect(custom(27), isNot(custom(26)));
    expect(custom(27), isNot(const ReportPeriod(PeriodOption.thisMonth)));
    expect(
      const ReportPeriod(PeriodOption.thisWeek),
      isNot(const ReportPeriod(PeriodOption.thisMonth)),
    );
  });
}
