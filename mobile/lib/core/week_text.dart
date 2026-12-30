import '../models/working_hours.dart';
import 'formats.dart';
import 'turkish_text.dart';

/// Çalışma saatlerinin ekrandaki yazılışı (docs/05 Ekran 19).
abstract final class WeekText {
  static const _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  /// "Cuma"; pazartesi 1, pazar 7'dir.
  static String day(int dayOfWeek) => _days[dayOfWeek - 1];

  /// "10:00–02:00", "Kapalı".
  static String hours(DayHours day) => switch (day) {
    DayHours(:final open?, :final close?) => '${Formats.hour(open)}–${Formats.hour(close)}',
    _ => 'Kapalı',
  };

  /// "Kapanış ertesi gün, cumartesi 02:00.", "24 saat açık."; aynı gün kapanıyorsa `null`.
  static String? closing(int dayOfWeek, DayHours day) => switch (day) {
    DayHours(:final open?, :final close?) when open == close => '24 saat açık.',
    DayHours(:final open?, :final close?) when close < open =>
      'Kapanış ertesi gün, ${_inSentence(_next(dayOfWeek))} ${Formats.hour(close)}.',
    _ => null,
  };

  /// Bir önceki saatlerden farkı olan ileri tarihli değişiklikler:
  /// "pazartesi–perşembe 16:00–00:00, pazar kapalı".
  static List<({DateTime from, String text})> changes(WorkingHours hours) {
    final changes = <({DateTime from, String text})>[];
    var previous = hours.current;
    for (final HoursChange(:from, :week) in hours.upcoming) {
      final text = _difference(previous, week);
      if (text.isNotEmpty) changes.add((from: from, text: text));
      previous = week;
    }
    return changes;
  }

  /// Art arda gelen ve yeni saati aynı olan günler birleşir.
  static String _difference(Week? old, Week week) {
    final parts = <({int first, int last, DayHours hours})>[];
    for (final MapEntry(key: day, value: hours) in week.entries) {
      if (old?[day] == hours) continue;
      final last = parts.lastOrNull;
      if (last != null && last.last == day - 1 && last.hours == hours) {
        parts.last = (first: last.first, last: day, hours: hours);
      } else {
        parts.add((first: day, last: day, hours: hours));
      }
    }
    return [
      for (final (:first, :last, :hours) in parts)
        '${_inSentence(first)}${last == first ? '' : '–${_inSentence(last)}'} '
            '${hours.isClosed ? 'kapalı' : WeekText.hours(hours)}',
    ].join(', ');
  }

  /// [dayOfWeek] gününün kapanışı ertesi günün açılışını geçiyor:
  /// "Cuma, cumartesi 11:00'de kapanıyor ama cumartesi 10:00'da açılıyor."
  static String overlap(int dayOfWeek, Week week) {
    final next = _next(dayOfWeek);
    final nextName = _inSentence(next);
    return '${day(dayOfWeek)}, $nextName ${_at(week[dayOfWeek]!.close!)} kapanıyor '
        'ama $nextName ${_at(week[next]!.open!)} açılıyor.';
  }

  static int _next(int dayOfWeek) => dayOfWeek % DateTime.daysPerWeek + 1;

  static String _inSentence(int dayOfWeek) => TurkishText.lower(day(dayOfWeek));

  /// "11:00'de".
  static String _at(int hour) => Formats.timeAt(DateTime.utc(0, 1, 1, hour));
}
