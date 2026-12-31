import 'package:flutter/foundation.dart';

import '../core/day_range.dart';

/// Raporlar'ın "Tarih seç" penceresindeki seçenekler, sırasıyla.
enum PeriodOption {
  thisWeek('Bu hafta'),
  thisMonth('Bu ay'),
  lastMonth('Geçen ay'),
  last30Days('Son 30 gün'),
  custom('Aralık seç');

  const PeriodOption(this.label);

  final String label;
}

/// Raporun tarihi. Hazır seçenekler günlerini saklamaz, her seferinde bugünden bulur.
@immutable
class ReportPeriod {
  const ReportPeriod(this.option) : _range = null, assert(option != PeriodOption.custom);

  const ReportPeriod.custom(DayRange range) : option = PeriodOption.custom, _range = range;

  final PeriodOption option;

  /// Yalnız seçilmiş aralıkta doludur.
  final DayRange? _range;

  DayRange days(DateTime today) => switch (option) {
    PeriodOption.thisWeek => DayRange(_daysBefore(today, today.weekday - 1), today),
    PeriodOption.thisMonth => DayRange(DateTime.utc(today.year, today.month), today),
    PeriodOption.lastMonth => DayRange(
      DateTime.utc(today.year, today.month - 1),
      DateTime.utc(today.year, today.month, 0),
    ),
    PeriodOption.last30Days => DayRange(_daysBefore(today, 29), today),
    PeriodOption.custom => _range!,
  };

  static DateTime _daysBefore(DateTime day, int count) =>
      DateTime.utc(day.year, day.month, day.day - count);

  @override
  bool operator ==(Object other) =>
      other is ReportPeriod && other.option == option && other._range == _range;

  @override
  int get hashCode => Object.hash(option, _range);
}
