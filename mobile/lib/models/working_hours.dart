import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';
import 'json_time.dart';

/// Bir günün açılış ve kapanış saati (FR-16).
///
/// Kapanış açılıştan büyük değilse ertesi günün saatidir; ikisi aynıysa saha
/// 24 saat açıktır.
@immutable
class DayHours {
  const DayHours(int this.open, int this.close);

  /// Sahanın kapalı olduğu gün.
  const DayHours.closed() : open = null, close = null;

  /// Kapalı günde ikisi de `null`'dır.
  final int? open;
  final int? close;

  bool get isClosed => open == null;

  @override
  bool operator ==(Object other) => other is DayHours && other.open == open && other.close == close;

  @override
  int get hashCode => Object.hash(open, close);
}

/// Haftanın saatleri: gün numarası (pazartesi 1, pazar 7) → saat. Yedi gün de vardır.
typedef Week = Map<int, DayHours>;

/// İleri tarihli saat değişikliği.
class HoursChange {
  const HoursChange(this.from, this.week);

  final DateTime from;
  final Week week;
}

/// Sahanın çalışma saatleri; backend'in `WorkingHoursResponse` cevabı.
class WorkingHours {
  const WorkingHours(this.current, this.upcoming);

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory WorkingHours.fromJson(dynamic json) => switch (json) {
    {'current': final Object? current, 'upcoming': final List<dynamic> upcoming} => WorkingHours(
      current == null ? null : _readWeek(current),
      [
        for (final change in upcoming)
          switch (change) {
            {'validFrom': final String from, 'days': final Object? days} => HoursChange(
              readDate(from),
              _readWeek(days),
            ),
            _ => throw const ServerError(),
          },
      ],
    ),
    _ => throw const ServerError(),
  };

  static Week _readWeek(dynamic json) {
    final days = {
      if (json is List)
        for (final day in json)
          if (day case {
            'dayOfWeek': final int day,
            'openHour': final int? open,
            'closeHour': final int? close,
          })
            day: open == null || close == null ? const DayHours.closed() : DayHours(open, close),
    };
    return {
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        day: days[day] ?? (throw const ServerError()),
    };
  }

  /// Bugün geçerli saatler; hiç yoksa `null`.
  final Week? current;

  /// İleri tarihli değişiklikler, tarih sırasıyla.
  final List<HoursChange> upcoming;

  /// [date] gününde geçerli saatler; `null` bugündür.
  Week? at(DateTime? date) {
    if (date == null) return current;
    return upcoming.where((change) => !change.from.isAfter(date)).lastOrNull?.week ?? current;
  }
}
