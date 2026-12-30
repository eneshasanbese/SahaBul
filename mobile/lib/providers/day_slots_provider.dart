import '../core/errors/app_error.dart';
import '../core/formats.dart';
import '../core/load_provider.dart';
import '../core/slot_text.dart';
import '../core/view_state.dart';
import '../models/day_slots.dart';
import '../models/slot_hold.dart';
import '../repositories/booking_repository.dart';
import '../repositories/discovery_repository.dart';

/// Saha sayfasında seçili gün, o günün saatleri ve seçilen saatin ayrılması.
class DaySlotsProvider extends LoadProvider<DaySlots> {
  /// [date] ve [hour], sayfanın adresinde gelen seçimdir.
  DaySlotsProvider(this._discovery, this._bookings, this._pitchId, {this._date, int? hour})
    : _requestedHour = hour;

  final DiscoveryRepository _discovery;
  final BookingRepository _bookings;
  final int _pitchId;

  /// Bugün seçiliyken `null`'dır; gece yarısı geçince gün kendiliğinden kayar.
  DateTime? _date;
  DateTime? _today;

  /// Adresteki saat; ilk cevapta seçilir veya unutulur.
  int? _requestedHour;
  BookableSlot? _selected;
  bool _holding = false;
  String? _holdError;

  /// Backend'e göre bugün; ilk cevap gelene kadar telefonun saatine göre.
  DateTime get today => _today ?? Formats.today();
  DateTime get selectedDay => _date ?? today;

  /// Boş olmadığı anlaşılınca `null` olur.
  BookableSlot? get selected => _selected;

  /// Ayırma isteği sürüyor; gün ve saat değişmez.
  bool get holding => _holding;

  /// Seçim çubuğunda duran yazı: saat dolmuş veya artık seçilemez (FR-27).
  String? get holdError => _holdError;

  @override
  Future<DaySlots> fetch() async {
    final request = lastRequest;
    DaySlots day;
    try {
      day = await _discovery.slots(_pitchId, _date);
    } on ApiError catch (error) {
      final isLatest = request == lastRequest;
      if (!isLatest || !error.hasCode('DATE_OUT_OF_RANGE')) rethrow;
      _date = null;
      _requestedHour = null;
      day = await _discovery.slots(_pitchId, null);
    }
    _today = day.today;
    if (_date == day.today) _date = null;
    return day;
  }

  @override
  bool replacesData(AppError error) => error.notFound;

  @override
  void changeState(ViewState<DaySlots> state) {
    if (state case DataState(:final data)) _keepSelection(data);
    super.changeState(state);
  }

  void _keepSelection(DaySlots day) {
    _selected = day.slots
        .where(
          (slot) =>
              slot.available &&
              (slot.startsAt == _selected?.startsAt || slot.hour == _requestedHour),
        )
        .firstOrNull;
    _requestedHour = null;
  }

  void selectDay(DateTime day) {
    if (_holding || day == selectedDay) return;
    _date = day == today ? null : day;
    _requestedHour = null;
    _selected = null;
    _holdError = null;
    load();
  }

  /// Saati seçer, seçiliyse seçimi kaldırır.
  void toggle(BookableSlot slot) {
    if (_holding) return;
    _selected = slot.startsAt == _selected?.startsAt ? null : slot;
    _holdError = null;
    changeState(state);
  }

  /// Saati ödeme için ayırır. Saat dolmuşsa veya artık seçilemiyorsa [holdError]'ı
  /// yazıp `null` döner; diğer hataları fırlatır.
  Future<SlotHold?> hold(BookableSlot slot) async {
    if (_holding) return null;
    // Süren yenileme, oyuncunun şimdi ayıracağı saati dolu getirebilir.
    if (state is DataState) ignorePendingRequest();
    _holding = true;
    _holdError = null;
    changeState(state);
    try {
      final hold = await _bookings.hold(_pitchId, slot.startsAt);
      _selected = null;
      return hold;
    } on ApiError catch (error) {
      _holdError = switch (error.code) {
        'SLOT_TAKEN' => SlotText.taken,
        'SLOT_NOT_BOOKABLE' => SlotText.notBookable,
        _ => null,
      };
      if (_holdError == null) rethrow;
      if (state case DataState(:final data)) setData(data.withTaken(slot.startsAt));
      refresh();
      return null;
    } finally {
      _holding = false;
      changeState(state);
    }
  }
}
