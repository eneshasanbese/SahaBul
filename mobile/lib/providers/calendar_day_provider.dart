import '../core/day_range.dart';
import '../core/errors/app_error.dart';
import '../core/formats.dart';
import '../core/load_provider.dart';
import '../core/view_state.dart';
import '../models/calendar.dart';
import '../repositories/calendar_repository.dart';
import 'calendar_provider.dart';

/// Takvimde seçili sahanın seçili günü ve saatlerindeki işlemler.
///
/// Sahibin askıda olduğu anlaşılırsa [CalendarProvider]'ı da yeniler (FR-70).
class CalendarDayProvider extends LoadProvider<CalendarDay> {
  CalendarDayProvider(this._calendar, this._business);

  final CalendarRepository _calendar;
  final CalendarProvider _business;

  int? _pitchId;

  /// Bugün seçiliyken `null`'dır; gece yarısı geçince gün kendiliğinden kayar.
  DateTime? _date;
  DateTime? _today;

  /// İşlemden sonra saatler henüz yenilenmedi.
  bool _outdated = false;

  /// Son işlem başarısız oldu; saatler ekrandakinden farklı olabilir.
  bool _failed = false;

  /// Süren [afterChange].
  Future<void>? _change;

  /// Sahalar gelene kadar `null`.
  int? get pitchId => _pitchId;

  /// Backend'e göre bugün; ilk cevap gelene kadar telefonun saatine göre.
  DateTime get today => _today ?? Formats.today();
  DateTime get selectedDay => _date ?? today;

  @override
  Future<CalendarDay> fetch() async {
    final request = lastRequest;
    CalendarDay day;
    try {
      day = await _calendar.day(_pitchId!, _date);
    } on ApiError catch (error) {
      final isLatest = request == lastRequest;
      if (!isLatest || _date == null || !error.hasCode('DATE_OUT_OF_RANGE')) rethrow;
      _date = null;
      day = await _calendar.day(_pitchId!, null);
    }
    // İşlemden önce gönderilmiş isteğin cevabı saatleri güncel saydırmaz.
    if (request == lastRequest) {
      _today = day.today;
      _outdated = false;
    }
    return day;
  }

  @override
  bool replacesData(AppError error) => _outdated;

  /// Sahayı veya günü değiştirir; verilmeyen korunur.
  void select({int? pitch, DateTime? day}) {
    if (pitch != null) _pitchId = pitch;
    if (day != null) _date = DayRange(day) == DayRange(today) ? null : day;
    _change = null;
    if (_pitchId == null) {
      notifyListeners();
    } else {
      load();
    }
  }

  /// İşlemden sonraki yenileme sürüyorsa yeni istek göndermez, onu bekler.
  @override
  Future<void> refresh() => _change ?? super.refresh();

  /// Yenileme başarısız olursa eski saatler ekranda kalmaz.
  Future<void> afterChange() {
    _outdated = true;
    _failed = false;
    late final Future<void> change;
    change = super.refresh().whenComplete(() {
      if (identical(_change, change)) _change = null;
    });
    return _change = change;
  }

  /// İşlem penceresi kapanınca çağrılır; işlem başarısız olduysa saatleri yeniler.
  Future<void> afterSheet() async {
    if (_failed) await afterChange();
  }

  Future<void> close(DateTime startsAt, int hourCount) =>
      _run((pitchId) => _calendar.close(pitchId, startsAt, hourCount));

  /// Saati başkası açtıysa açılmış sayılır.
  Future<void> reopen(int closureId) => _run((pitchId) async {
    try {
      await _calendar.reopen(pitchId, closureId);
    } on ApiError catch (error) {
      if (!error.hasCode('NOT_FOUND')) rethrow;
    }
  });

  /// [answerLost], önceki denemenin cevabı gelmediyse `true`'dur: o deneme
  /// kaydolduysa "saat dolu" hatası başarı sayılır.
  Future<void> addPhoneBooking(
    DateTime startsAt, {
    required String customerName,
    required String customerPhone,
    required bool answerLost,
  }) async {
    try {
      await _run(
        (pitchId) => _calendar.addPhoneBooking(
          pitchId,
          startsAt,
          customerName: customerName,
          customerPhone: customerPhone,
        ),
      );
    } on ApiError catch (error) {
      if (!answerLost || !error.hasCode('SLOT_TAKEN')) rethrow;
      await afterChange();
      if (!_hasPhoneBooking(startsAt, customerName)) rethrow;
    }
  }

  /// İşlemi yapar, ardından saatlerin yenilenmesini bekler.
  Future<void> _run(Future<void> Function(int pitchId) action) async {
    try {
      await action(_pitchId!);
    } on AppError catch (error) {
      _failed = true;
      if (error.ownerSuspended) _business.refresh();
      rethrow;
    }
    await afterChange();
  }

  bool _hasPhoneBooking(DateTime startsAt, String customerName) => switch (state) {
    DataState(:final data) => data.slots.any(
      (slot) =>
          slot.type == SlotType.phone &&
          slot.startsAt == startsAt &&
          slot.customerName == customerName,
    ),
    _ => false,
  };
}
