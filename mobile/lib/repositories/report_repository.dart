import '../core/day_range.dart';
import '../models/json_time.dart';
import '../models/report.dart';
import '../services/api_client.dart';

/// Sahibin doluluk ve gelir raporu.
class ReportRepository {
  const ReportRepository(this._api);

  final ApiClient _api;

  /// [pitchId] verilmezse bütün sahaların raporudur.
  Future<Report> get(DayRange days, {int? pitchId}) async => Report.fromJson(
    await _api.get(
      '/api/business/report',
      query: {'from': writeDate(days.first), 'to': writeDate(days.end), 'pitchId': ?pitchId},
    ),
  );
}
