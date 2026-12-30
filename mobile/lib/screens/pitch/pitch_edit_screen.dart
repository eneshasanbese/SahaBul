import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/view_state.dart';
import '../../models/pitch_detail.dart';
import '../../models/session_user.dart';
import '../../providers/pitch_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/working_hours_provider.dart';
import '../../repositories/pitch_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/pitch/owner_suspended_view.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/form_skeleton.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/inner_header.dart';
import 'hours_tab.dart';
import 'pitch_info_tab.dart';
import 'prices_tab.dart';

/// Sekmeler; adları adresteki `tab` değeridir.
enum _Tab {
  info('Bilgiler', 'Bilgilerde yaptığın değişiklik silinir.'),
  hours('Çalışma saatleri', 'Çalışma saatlerinde yaptığın değişiklik silinir.'),
  prices('Fiyatlar', 'Fiyatlarda yaptığın değişiklik silinir.');

  const _Tab(this.label, this.leaveText);

  final String label;

  /// Çıkış onayının açıklaması.
  final String leaveText;
}

/// Ekran 19: Saha düzenle.
class PitchEditScreen extends StatefulWidget {
  const PitchEditScreen(this.pitchId, {super.key, this.tab});

  final int pitchId;

  /// İlk açılan sekme; tanınmıyorsa veya role kapalıysa Bilgiler açılır.
  final String? tab;

  @override
  State<PitchEditScreen> createState() => _PitchEditScreenState();
}

class _PitchEditScreenState extends State<PitchEditScreen> {
  late final _isOwner = context.read<SessionProvider>().user?.role == UserRole.owner;
  late final _tabs = [_Tab.info, _Tab.hours, if (_isOwner) _Tab.prices];
  late final _pitches = PitchRepository(context.read<ApiClient>());
  late final _pitch = PitchProvider(_pitches, widget.pitchId);

  /// Çalışma saatleri sekmesi ilk açılınca oluşur ve ekranla yaşar.
  WorkingHoursProvider? _hours;
  late _Tab _tab = _tabs.where((tab) => tab.name == widget.tab).firstOrNull ?? _Tab.info;
  late final _guard = EditGuard(_tab.leaveText);
  String _title = 'Saha düzenle';

  @override
  void initState() {
    super.initState();
    _pitch
      ..load()
      ..addListener(_onPitchChanged);
    _loadHours();
  }

  @override
  void dispose() {
    _hours?.dispose();
    _pitch.dispose();
    _guard.dispose();
    super.dispose();
  }

  void _loadHours() {
    if (_tab == _Tab.hours) _hours ??= WorkingHoursProvider(_pitches, _pitch)..load();
  }

  void _refresh() {
    _pitch.refresh();
    _hours?.refresh();
  }

  void _onPitchChanged() {
    switch (_pitch.state) {
      case DataState(:final data):
        if (data.info.name != _title) setState(() => _title = data.info.name);
      case ErrorState():
        // Form kalktı; kaydedilmemiş bilgi için çıkış onayı sorulmaz.
        _guard.report(dirty: false, busy: false);
      case LoadingState() || EmptyState():
        break;
    }
  }

  Future<void> _select(int index) async {
    final tab = _tabs[index];
    if (tab == _tab || !await _guard.canLeave(context) || !mounted) return;
    _guard
      ..report(dirty: false, busy: false)
      ..text = tab.leaveText;
    setState(() => _tab = tab);
    _loadHours();
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _refresh,
    child: EditGuardScope(
      _guard,
      child: Scaffold(
        body: Column(
          children: [
            InnerHeader(_title),
            AppTabs([for (final tab in _tabs) tab.label], _tabs.indexOf(_tab), _select),
            Expanded(
              child: StateBuilder(
                _pitch,
                const FormSkeleton(),
                const SizedBox.shrink(),
                (_, pitch) => _content(pitch),
                error: _errorView,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _content(PitchDetail pitch) => switch (_tab) {
    _Tab.info => PitchInfoTab(_pitch, pitch, _guard, isOwner: _isOwner),
    _Tab.hours => StateBuilder(
      _hours!,
      const FormSkeleton(),
      const SizedBox.shrink(),
      (_, hours) => HoursTab(_hours!, hours, _guard),
      error: _errorView,
    ),
    _Tab.prices => PricesTab(_pitch, pitch, _guard),
  };

  static Widget? _errorView(AppError error) =>
      error.ownerSuspended ? const OwnerSuspendedView() : null;
}
