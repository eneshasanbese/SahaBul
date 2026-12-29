import 'package:flutter/foundation.dart';

/// Ay takvimindeki seçim: tek gün veya aralık.
///
/// Tek günde ve aralığın yalnız başlangıcı seçiliyken [last] `null`'dır.
@immutable
class DayRange {
  DayRange(DateTime first, [DateTime? last])
    : first = _dayOf(first),
      last = last == null ? null : _dayOf(last);

  final DateTime first;
  final DateTime? last;

  DateTime get end => last ?? first;

  /// Aralık seçiminde güne dokunma (docs/05 Ekran 21, "Aralık seç").
  DayRange tap(DateTime day) {
    final startsAgain = last != null || _dayOf(day).isBefore(first);
    return startsAgain ? DayRange(day) : DayRange(first, day);
  }

  static DateTime _dayOf(DateTime time) => DateTime.utc(time.year, time.month, time.day);

  @override
  bool operator ==(Object other) => other is DayRange && other.first == first && other.last == last;

  @override
  int get hashCode => Object.hash(first, last);
}
