import '../core/load_provider.dart';
import '../models/calendar.dart';
import '../repositories/calendar_repository.dart';

/// İşletmenin takvimdeki sahaları; saha yoksa boş durumdur.
class CalendarProvider extends LoadProvider<CalendarData> {
  CalendarProvider(this._calendar, this.businessId);

  final CalendarRepository _calendar;

  /// Yöneticinin açtığı işletme; sahip ve çalışanda `null`.
  final int? businessId;

  String? _businessName;

  /// İlk cevap gelene kadar `null`; sahası olmayan işletmede de doludur.
  String? get businessName => _businessName;

  @override
  Future<CalendarData> fetch() async {
    final data = await _calendar.calendar(businessId);
    _businessName = data.businessName;
    return data;
  }

  @override
  bool isEmpty(CalendarData data) => data.pitches.isEmpty;
}
