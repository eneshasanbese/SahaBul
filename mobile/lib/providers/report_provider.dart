import '../core/formats.dart';
import '../core/load_provider.dart';
import '../models/report.dart';
import '../models/report_period.dart';
import '../repositories/report_repository.dart';

/// Seçili saha ve tarihin raporu (FR-59, FR-60).
class ReportProvider extends LoadProvider<Report> {
  ReportProvider(this._reports);

  final ReportRepository _reports;

  int? _pitchId;
  ReportPeriod _period = const ReportPeriod(PeriodOption.thisMonth);
  List<ReportPitch>? _pitches;

  /// `null` ise bütün sahalar.
  int? get pitchId => _pitchId;
  ReportPeriod get period => _period;

  /// Son cevaptaki sahalar; ilk cevap gelene kadar `null`.
  List<ReportPitch>? get pitches => _pitches;

  @override
  Future<Report> fetch() async {
    final report = await _reports.get(_period.days(Formats.today()), pitchId: _pitchId);
    _pitches = report.pitches;
    return report;
  }

  @override
  bool isEmpty(Report data) => data.occupancyPercent == null;

  void selectPitch(int? id) {
    if (id == _pitchId) return;
    _pitchId = id;
    load();
  }

  void selectPeriod(ReportPeriod period) {
    if (period == _period) return;
    _period = period;
    load();
  }
}
