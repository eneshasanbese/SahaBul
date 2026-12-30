import 'countdown.dart';
import 'formats.dart';

/// Filtrede seçilebilen günler ve saatler; Türkiye saatine bakar (docs/05 Ekran 7).
abstract final class HourOptions {
  static const _daysAfter = 14;
  static const _lastHour = 23;

  /// Bugün ve sonraki 14 gün; hiç saati kalmayan bugün listede yoktur.
  static List<DateTime> days() {
    final today = Formats.today();
    return [for (var i = 0; i <= _daysAfter; i++) today.add(Duration(days: i))]
        .where((day) => !started(day, _lastHour))
        .toList();
  }

  /// [day] gününün başlamamış saatleri.
  static List<int> hours(DateTime day) => [
    for (var hour = 0; hour <= _lastHour; hour++)
      if (!started(day, hour)) hour,
  ];

  /// Saat, tam başladığı anda da başlamış sayılır.
  static bool started(DateTime day, int hour) =>
      !DateTime.utc(day.year, day.month, day.day, hour).isAfter(Formats.turkey(Countdown.now()));
}
