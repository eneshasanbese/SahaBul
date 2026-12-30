import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/day_range.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/calendar.dart';
import '../../models/session_user.dart';
import '../../providers/calendar_day_provider.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/calendar_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/calendar/day_summary.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/day_picker.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/main_header.dart';
import 'close_slots_sheet.dart';
import 'phone_booking_sheet.dart';
import 'reopen_slot_sheet.dart';
import 'slot_list.dart';
import 'slot_sheet.dart';

/// Ekran 17: Takvim.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.businessId});

  /// Yöneticinin İşletmeler'den açtığı işletme; sahip ve çalışanda `null`.
  final int? businessId;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _side = 18.0;

  /// Kısa ekranda gün özetine ve saatlere kalan en az yer; üstteki parçalar kalan
  /// yere sığmazsa kendi içinde kayar (FR-65).
  static const _minDayHeight = 160.0;
  static const _daysBefore = 30;
  static const _daysAfter = 14;

  late final _repository = CalendarRepository(context.read<ApiClient>());
  late final _business = CalendarProvider(_repository, widget.businessId);
  late final _day = CalendarDayProvider(_repository, _business);
  late final _changes = Listenable.merge([_business, _day]);
  late final AppLifecycleListener _lifecycle;

  bool get _isAdmin => widget.businessId != null;

  @override
  void initState() {
    super.initState();
    _business
      ..addListener(_selectFirstPitch)
      ..load();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _business.dispose();
    _day.dispose();
    super.dispose();
  }

  void _selectFirstPitch() {
    if (_business.state case DataState(:final data)) {
      final selected = data.pitches.any((pitch) => pitch.id == _day.pitchId);
      if (!selected) _day.select(pitch: data.pitches.first.id);
    }
  }

  void _refresh() {
    _business.refresh();
    if (_day.pitchId != null) _day.refresh();
  }

  void _selectPitch(CalendarPitch pitch) {
    if (pitch.id != _day.pitchId) _day.select(pitch: pitch.id);
  }

  void _selectDay(DateTime day) {
    if (DayRange(day) != DayRange(_day.selectedDay)) _day.select(day: day);
  }

  /// Yönetici ve askıdaki sahibin çalışanı takvimi yalnız görür (FR-69, FR-70).
  bool _canEdit(CalendarData business) => !_isAdmin && !business.ownerSuspended;

  VoidCallback? _tapOf(CalendarData business, CalendarDay day, CalendarSlot slot) {
    if (slot.bookingId case final bookingId?) {
      return () => context.push(AppRoutes.booking(bookingId));
    }
    if (slot.started || !_canEdit(business)) return null;
    final pitch = business.pitches.firstWhere((pitch) => pitch.id == _day.pitchId).name;
    return switch (slot.type) {
      SlotType.free => () => _openFree(pitch, day, slot),
      SlotType.closed => () => showReopenSlotSheet(context, _day, pitch, slot),
      SlotType.app || SlotType.phone || SlotType.held => null,
    };
  }

  Future<void> _openFree(String pitch, CalendarDay day, CalendarSlot slot) async {
    final action = await showSlotSheet(context, pitch, day, slot);
    if (!mounted) return;
    await switch (action) {
      SlotAction.addPhoneBooking => showPhoneBookingSheet(context, _day, pitch, slot),
      SlotAction.close => showCloseSlotsSheet(context, _day, pitch, day, slot),
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _refresh,
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: ListenableBuilder(
        listenable: _changes,
        builder: (_, _) => LayoutBuilder(
          builder: (_, constraints) => Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: max(0, constraints.maxHeight - _minDayHeight),
                ),
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    children: [
                      _isAdmin
                          ? InnerHeader(_business.businessName ?? 'Takvim')
                          : const MainHeader('Takvim'),
                      ..._aboveDay(),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: StateBuilder(
                  _business,
                  const _Skeleton(),
                  _empty(),
                  (_, business) => StateBuilder(
                    _day,
                    const _Skeleton(),
                    const SizedBox.shrink(),
                    (_, day) => _content(business, day),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  bool get _showsSuspended => switch (_business.state) {
    DataState(:final data) => data.ownerSuspended && !_isAdmin,
    _ => false,
  };

  /// Sahalar, askı kutusu ve gün seçici; saatler yüklenirken de yerinde kalır.
  List<Widget> _aboveDay() {
    final state = _business.state;
    final business = state is DataState<CalendarData> ? state.data : null;
    if (business == null && state is! LoadingState) return const [];
    final today = _day.today;
    return [
      if (business != null)
        AppTabs(
          [for (final pitch in business.pitches) pitch.name],
          business.pitches.indexWhere((pitch) => pitch.id == _day.pitchId),
          (index) => _selectPitch(business.pitches[index]),
        ),
      if (_showsSuspended)
        const ContentWidth(
          child: Padding(
            padding: EdgeInsets.fromLTRB(_side, 16, _side, 0),
            child: InfoBox(
              '**İşletme sahibinin hesabı askıda.** Yalnız takvimi görebilir ve rezervasyon iptal '
              'edebilirsin.',
              icon: LucideIcons.triangleAlert,
            ),
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 13),
        child: DayPicker(
          [for (var i = -_daysBefore; i <= _daysAfter; i++) today.add(Duration(days: i))],
          today,
          _day.selectedDay,
          _selectDay,
        ),
      ),
    ];
  }

  Widget _content(CalendarData business, CalendarDay day) => Column(
    children: [
      ContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_side, 0, _side, 10),
          child: DaySummary(day.date, day.counts),
        ),
      ),
      Expanded(
        child: SlotList(
          // Yeni yüklenen gün baştan kaydırılır, yenilenen gün yerinde kalır.
          key: ValueKey(_day.loadCount),
          day,
          (slot) => _tapOf(business, day, slot),
          canEdit: _canEdit(business),
        ),
      ),
    ],
  );

  Widget _empty() {
    if (_isAdmin) return _noPitch('Henüz saha yok', 'İşletme sahibi henüz saha eklemedi.');
    return context.read<SessionProvider>().user?.role == UserRole.owner
        ? _noPitch('Henüz sahan yok', "Sahalar'dan ilk sahanı ekleyince saatleri burada görünür.")
        : _noPitch('Henüz saha yok', 'İşletme sahibi saha ekleyince saatleri burada görünür.');
  }

  static Widget _noPitch(String title, String text) =>
      StatusView(LucideIcons.landPlot, title, text);
}

/// Gün özetinin ve sekiz saatin iskeleti.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _CalendarScreenState._side),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        const SkeletonBox(150, 16, 5),
        for (var i = 0; i < 8; i++)
          const Row(
            children: [
              SizedBox(
                width: 50,
                child: Align(alignment: Alignment.centerLeft, child: SkeletonBox(34, 14, 5)),
              ),
              Expanded(child: SkeletonBox(double.infinity, 52, 12)),
            ],
          ),
      ],
    ),
  );
}
