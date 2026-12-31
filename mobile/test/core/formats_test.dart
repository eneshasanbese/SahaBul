import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/formats.dart';

import '../support/spoken_suffix.dart';

final _today = DateTime.utc(2026, 12, 24);
final _saturday = DateTime.utc(2026, 12, 26, 21);

const _months = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

void main() {
  test('tarih: yıl yalnız bu yıl değilse yazılır', () {
    expect(Formats.date(DateTime.utc(2026, 12, 20), today: _today), '20 Aralık');
    expect(Formats.date(DateTime.utc(2025, 12, 20), today: _today), '20 Aralık 2025');
    expect(Formats.dayDate(_saturday), 'Cmt 26 Aralık');
    expect(Formats.shortDate(_saturday), 'Cmt 26 Ara');
    expect(Formats.shortDateTime(_saturday), 'Cmt 26 Ara, 21:00');
    expect(Formats.monthYear(DateTime.utc(2027)), 'Ocak 2027');
  });

  test('gün başlığı: bugün, dün, sonra tarih', () {
    final newYear = DateTime.utc(2027);
    for (final (day, name) in [
      (DateTime.utc(2027, 1, 1, 23, 59), 'Bugün'),
      (DateTime.utc(2026, 12, 31, 23, 59), 'Dün'),
      (DateTime.utc(2026, 12, 31), 'Dün'),
      (DateTime.utc(2026, 12, 30, 23, 59), '30 Aralık 2026'),
      (DateTime.utc(2027, 1, 2), '2 Ocak'),
    ]) {
      expect(Formats.dayName(day, today: newYear), name, reason: '$day');
    }
  });

  test('kısa gün ve ay adları', () {
    expect(Formats.weekdays, ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']);
    expect([
      for (var day = 21; day <= 27; day++) Formats.weekday(DateTime.utc(2026, 12, day)),
    ], Formats.weekdays);
    expect(
      [for (var month = 1; month <= 12; month++) Formats.shortMonth(DateTime.utc(2026, month))],
      ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'],
    );
  });

  test('ekli tarih: 12 ay', () {
    for (final (index, month) in _months.indexed) {
      final day = DateTime.utc(2026, index + 1, 10);
      expect(Formats.date(day, today: _today), '10 $month');
      expect(Formats.dateAt(day, today: _today), "10 $month'${locativeOf(month.toLowerCase())}");
      expect(
        Formats.dateSince(day, today: _today),
        "10 $month'${locativeOf(month.toLowerCase())}n beri",
      );
      expect(
        Formats.dateUntil(day, today: _today),
        "10 $month'${dativeOf(month.toLowerCase())} kadar",
      );
    }
  });

  test('ekli tarih: yıl yazılınca ek yıla gelir, 2024–2040', () {
    for (var year = 2024; year <= 2040; year++) {
      final day = DateTime.utc(year, 1, 3);
      final today = DateTime.utc(2000);
      final spoken = spokenNumber(year);
      expect(Formats.dateAt(day, today: today), "3 Ocak $year'${locativeOf(spoken)}");
      expect(Formats.dateSince(day, today: today), "3 Ocak $year'${locativeOf(spoken)}n beri");
      expect(Formats.dateUntil(day, today: today), "3 Ocak $year'${dativeOf(spoken)} kadar");
    }
  });

  test('ekli tarih: dokümandaki örnekler', () {
    expect(Formats.dateAt(DateTime.utc(2026, 12, 22), today: _today), "22 Aralık'ta");
    expect(Formats.dateAt(DateTime.utc(2025, 12, 20), today: _today), "20 Aralık 2025'te");
    expect(Formats.dateUntil(DateTime.utc(2026, 12, 29), today: _today), "29 Aralık'a kadar");
    expect(Formats.dateUntil(DateTime.utc(2027, 1, 3), today: _today), "3 Ocak 2027'ye kadar");
    expect(Formats.dateSince(DateTime.utc(2026, 9, 10), today: _today), "10 Eylül'den beri");
  });

  test('tarih aralığı', () {
    String range(DateTime first, DateTime last) => Formats.dayRange(first, last, today: _today);

    expect(range(DateTime.utc(2026, 12, 24), DateTime.utc(2026, 12, 24)), '24 Aralık');
    expect(range(DateTime.utc(2026, 12), DateTime.utc(2026, 12, 24)), '1–24 Aralık');
    expect(range(DateTime.utc(2025, 12), DateTime.utc(2025, 12, 24)), '1–24 Aralık 2025');
    expect(range(DateTime.utc(2026, 11, 28), DateTime.utc(2026, 12, 24)), '28 Kas – 24 Ara');
    expect(range(DateTime.utc(2025, 11, 28), DateTime.utc(2025, 12, 24)), '28 Kas – 24 Ara 2025');
    expect(range(DateTime.utc(2025, 12, 28), DateTime.utc(2026, 1, 5)), '28 Ara 2025 – 5 Oca 2026');
    expect(
      range(DateTime.utc(2025, 12, 5), DateTime.utc(2026, 12, 24)),
      '5 Ara 2025 – 24 Ara 2026',
    );
  });

  test('saat ve saat aralığı', () {
    expect(Formats.time(DateTime.utc(2026, 1, 1, 9)), '09:00');
    expect(Formats.time(_saturday), '21:00');
    expect(Formats.hour(9), '09:00');
    expect(Formats.hour(0), '00:00');
    expect(Formats.hourRange(21), '21:00–22:00');
    expect(Formats.hourRange(9), '09:00–10:00');
    expect(Formats.hourRange(23), '23:00–00:00');
  });

  test('ekli saat: bir günün 1440 dakikası', () {
    for (var minute = 0; minute < 1440; minute++) {
      final time = DateTime.utc(2026, 1, 1, 0, minute);
      final spoken = spokenNumber(time.minute == 0 ? time.hour : time.minute);
      expect(Formats.timeAt(time), "${Formats.time(time)}'${locativeOf(spoken)}");
    }
    expect(Formats.timeAt(DateTime.utc(2026, 1, 1, 18, 7)), "18:07'de");
    expect(Formats.timeAt(DateTime.utc(2026, 1, 1, 18, 30)), "18:30'da");
    expect(Formats.timeAt(DateTime.utc(2026, 1, 1, 18, 40)), "18:40'ta");
    expect(Formats.timeAt(DateTime.utc(2026, 1, 1, 10)), "10:00'da");
    expect(Formats.timeAt(DateTime.utc(2026)), "00:00'da");
  });

  test('para', () {
    expect(Formats.money(1500), '1.500 TL');
    expect(Formats.money(1500.0), '1.500 TL');
    expect(Formats.money(1250.5), '1.250,50 TL');
    expect(Formats.money(0), '0 TL');
    expect(Formats.moneyRange(1000, 1500), '1.000–1.500 TL');
    expect(Formats.moneyRange(999.9, 1500), '999,90–1.500 TL');
    expect(Formats.fee(150), '150 TL');
    expect(Formats.fee(0), 'Ücretsiz');
  });

  test('puan, sayı ve yüzde', () {
    expect(Formats.rating(4), '4,0');
    expect(Formats.rating(4.6), '4,6');
    expect(Formats.count(38), '38');
    expect(Formats.count(1204), '1.204');
    expect(Formats.percent(57.5), '%58');
    expect(Formats.percent(57.4), '%57');
  });

  test('sayının "-ı" eki', () {
    expect(
      [
        for (final n in [0, 1, 2, 6, 9, 10, 40, 70, 100, 184, 1000, 1204]) Formats.countOf(n),
      ],
      [
        "0'ı",
        "1'i",
        "2'si",
        "6'sı",
        "9'u",
        "10'u",
        "40'ı",
        "70'i",
        "100'ü",
        "184'ü",
        "1.000'i",
        "1.204'ü",
      ],
    );
    for (var n = 0; n <= 1100; n++) {
      expect(Formats.countOf(n), "${Formats.count(n)}'${possessedOf(spokenNumber(n))}");
    }
  });

  test('telefon', () {
    expect(Formats.phone('+905001112233'), '+90 500 111 22 33');
    expect(Formats.phoneGroups('500'), '500');
    expect(Formats.phoneGroups('5001'), '500 1');
    expect(Formats.phoneGroups('5001112'), '500 111 2');
  });

  test('Türkiye saati telefonun saat diliminden bağımsızdır', () {
    final instant = DateTime.parse('2026-12-31T21:00:00Z');
    expect(Formats.turkey(instant), DateTime.utc(2027));
    expect(Formats.turkey(instant.toLocal()), DateTime.utc(2027));
    expect(Formats.time(Formats.turkey(instant)), '00:00');
    expect(Formats.date(Formats.turkey(instant), today: DateTime.utc(2027, 5)), '1 Ocak');
  });

  test('bugün, Türkiye tarihidir', () {
    addTearDown(() => Countdown.now = DateTime.now);
    final newYear = DateTime.parse('2026-12-31T21:30:00Z');

    Countdown.now = () => newYear;
    expect(Formats.today(), DateTime.utc(2027));
    Countdown.now = () => newYear.toLocal();
    expect(Formats.today(), DateTime.utc(2027));
    Countdown.now = () => newYear.subtract(const Duration(hours: 1));
    expect(Formats.today(), DateTime.utc(2026, 12, 31));
  });
}
