import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/calendar.dart';

import '../support/calendar_json.dart';

CalendarDay _day({
  List<Map<String, dynamic>>? slots,
  String date = '2026-12-26',
  String today = '2026-12-26',
}) => CalendarDay.fromJson(calendarDayJson(slots: slots, date: date, today: today));

Map<String, dynamic> _booking(int hour, {bool started = false, int day = 26}) => slotJson(
  hour,
  'APP',
  day: day,
  started: started,
  fields: {'bookingId': 1, 'customerName': 'Örnek Oyuncu', 'price': 900},
);

Map<String, dynamic> _free(int hour, {bool started = false, int day = 26}) =>
    slotJson(hour, 'FREE', day: day, started: started, fields: {'price': 900});

void main() {
  test('işletmenin sahaları okunur', () {
    final data = CalendarData.fromJson(calendarJson(ownerSuspended: true));
    expect((data.businessName, data.ownerSuspended), ('Örnek Halı Saha', true));
    expect(
      [for (final pitch in data.pitches) (pitch.id, pitch.name)],
      [(4, 'A Sahası'), (5, 'B Sahası')],
    );
  });

  test('günün saatleri türüne göre okunur, saat Türkiye saatidir', () {
    final day = _day();
    expect((day.date, day.today), (DateTime.utc(2026, 12, 26), DateTime.utc(2026, 12, 26)));
    expect((day.published, day.hoursEntered), (true, true));
    expect([for (final slot in day.slots) slot.hour].take(3), [0, 1, 10]);

    CalendarSlot at(int hour) => day.slots.firstWhere((slot) => slot.hour == hour);
    final app = at(10);
    expect(
      (app.type, app.started, app.bookingId, app.customerName, app.price),
      (SlotType.app, true, 80, 'Örnek Oyuncu', 900),
    );
    expect((at(18).type, at(18).price), (SlotType.phone, 1250.5));
    expect((at(19).type, at(19).holdExpiresAt), (SlotType.held, DateTime.utc(2026, 12, 26, 15, 7)));
    expect(
      (at(22).type, at(22).closureId, at(22).closedByName),
      (SlotType.closed, 7, 'Örnek Çalışan'),
    );
    expect((at(20).type, at(20).started, at(20).price), (SlotType.free, false, 1500));
    expect(_day(slots: slotsJson(price: null)).slots.last.price, isNull);
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    for (final slot in [
      slotJson(10, 'APP'),
      slotJson(10, 'PHONE'),
      slotJson(10, 'HELD'),
      slotJson(10, 'CLOSED'),
      slotJson(10, 'BASKA', fields: {'price': 900}),
      {'type': 'FREE'},
    ]) {
      expect(() => _day(slots: [slot]), throwsA(isA<ServerError>()), reason: '$slot');
    }
    expect(() => CalendarDay.fromJson(const {}), throwsA(isA<ServerError>()));
    expect(() => CalendarData.fromJson(const {}), throwsA(isA<ServerError>()));
  });

  test('FR-18: yalnız kapalı kalınan sürede not vardır', () {
    List<String> gaps(CalendarDay day) => [
      for (var index = 0; index < day.slots.length; index++) ?day.gapBefore(index),
    ];
    expect(gaps(_day()), ['02:00–10:00 arası kapalı']);
    expect(_day().gapBefore(2), '02:00–10:00 arası kapalı');
    expect(gaps(_day(slots: [_free(9), _free(12), _free(14)])), [
      '10:00–12:00 arası kapalı',
      '13:00–14:00 arası kapalı',
    ]);
    expect(gaps(_day(slots: [])), isEmpty);
  });

  test('iki kaynağın rezervasyonları birlikte, boş saatlerin başlamamışları sayılır', () {
    expect(_day().counts, '2 rezervasyon · 3 boş saat');
    expect(_day(slots: [_booking(20)]).counts, '1 rezervasyon · 0 boş saat');
    expect(
      _day(slots: [_booking(10, started: true), _free(11, started: true)]).counts,
      '1 rezervasyon',
    );
    expect(_day(slots: []).counts, isNull);
  });

  test('içinde bulunulan saat yalnız bugünde vardır', () {
    final day = _day();
    expect(day.slots[day.current].hour, 17);
    expect(_day(slots: [_free(20)]).current, -1);
    expect(_day(date: '2026-12-25').current, -1);
  });

  test('FR-20: kapatma başlamamış saatlerden başlar, boşlukta ve gece yarısında durur', () {
    final day = _day();
    expect([for (final slot in day.startOptions) slot.hour], [18, 19, 20, 21, 22, 23]);
    expect([for (final slot in day.startOptions) day.span(slot)], [6, 5, 4, 3, 2, 1]);

    final split = _day(slots: [_free(20), _free(21), _free(23)]);
    expect([for (final slot in split.slots) split.span(slot)], [2, 1, 1]);
  });
}
