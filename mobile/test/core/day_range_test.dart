import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/day_range.dart';

void main() {
  DateTime day(int day) => DateTime.utc(2026, 12, day);

  test('önce başlangıç, sonra bitiş seçilir; üçüncü dokunuş yeni başlangıçtır', () {
    final start = DayRange(day(1), day(24)).tap(day(5));
    expect(start, DayRange(day(5)));
    expect(start.last, isNull);
    expect(start.end, day(5));

    final range = start.tap(day(9));
    expect(range, DayRange(day(5), day(9)));
    expect(range.end, day(9));

    expect(range.tap(day(12)), DayRange(day(12)));
  });

  test('başlangıçtan önceki gün yeni başlangıçtır', () {
    expect(DayRange(day(5)).tap(day(3)), DayRange(day(3)));
  });

  test('başlangıca yeniden dokununca aralık tek gündür', () {
    expect(DayRange(day(5)).tap(day(5)), DayRange(day(5), day(5)));
  });

  test('saat ve saat dilimi günü değiştirmez', () {
    expect(DayRange(DateTime(2026, 12, 5, 23, 30)), DayRange(day(5)));
    expect(DayRange(day(5)).hashCode, DayRange(DateTime(2026, 12, 5, 1)).hashCode);
    expect(DayRange(day(5)), isNot(DayRange(day(5), day(5))));
  });
}
