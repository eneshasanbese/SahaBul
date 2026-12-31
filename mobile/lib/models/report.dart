import '../core/errors/app_error.dart';

/// Doluluk ve gelir; backend'in `ReportResponse` cevabı.
class Report {
  const Report({
    required this.pitches,
    required this.openHours,
    required this.bookedHours,
    required this.closedHours,
    required this.occupancyPercent,
    required this.appBookings,
    required this.appIncome,
    required this.phoneBookings,
    required this.phoneIncome,
    required this.totalIncome,
    required this.occupancy,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory Report.fromJson(dynamic json) => switch (json) {
    {
      'pitches': final List<dynamic> pitches,
      'openHours': final int openHours,
      'bookedHours': final int bookedHours,
      'closedHours': final int closedHours,
      'occupancyPercent': final int? occupancyPercent,
      'appBookings': final int appBookings,
      'appIncome': final num appIncome,
      'phoneBookings': final int phoneBookings,
      'phoneIncome': final num phoneIncome,
      'totalIncome': final num totalIncome,
      'occupancy': final List<dynamic> occupancy,
    } =>
      Report(
        pitches: [for (final pitch in pitches) ReportPitch.fromJson(pitch)],
        openHours: openHours,
        bookedHours: bookedHours,
        closedHours: closedHours,
        occupancyPercent: occupancyPercent,
        appBookings: appBookings,
        appIncome: appIncome,
        phoneBookings: phoneBookings,
        phoneIncome: phoneIncome,
        totalIncome: totalIncome,
        occupancy: [for (final row in occupancy) OccupancyRow.fromJson(row)],
      ),
    _ => throw const ServerError(),
  };

  /// İşletmenin bütün sahaları, ekleniş sırasıyla.
  final List<ReportPitch> pitches;

  /// Kapatılmamış açık saatler.
  final int openHours;
  final int bookedHours;
  final int closedHours;

  /// Açık saat yoksa `null`.
  final int? occupancyPercent;

  final int appBookings;

  /// İadeler düşülmüştür.
  final num appIncome;
  final int phoneBookings;
  final num phoneIncome;
  final num totalIncome;

  /// Aralıkta en az bir gün açık olan saatler, 00:00'dan başlayarak.
  final List<OccupancyRow> occupancy;
}

class ReportPitch {
  const ReportPitch(this.id, this.name);

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory ReportPitch.fromJson(dynamic json) => switch (json) {
    {'id': final int id, 'name': final String name} => ReportPitch(id, name),
    _ => throw const ServerError(),
  };

  final int id;
  final String name;
}

/// Bir saatin haftanın günlerine göre doluluğu.
class OccupancyRow {
  const OccupancyRow(this.hour, this.percents);

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory OccupancyRow.fromJson(dynamic json) => switch (json) {
    {'hour': final int hour, 'percents': final List<dynamic> percents}
        when percents.length == DateTime.daysPerWeek =>
      OccupancyRow(hour, [
        for (final percent in percents)
          switch (percent) {
            final int? percent => percent,
            _ => throw const ServerError(),
          },
      ]),
    _ => throw const ServerError(),
  };

  final int hour;

  /// Pazartesiden pazara yüzdeler; o gün o saatte hiç açık olunmadıysa `null`.
  final List<int?> percents;
}
