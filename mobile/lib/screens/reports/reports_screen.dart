import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/report.dart';
import '../../models/report_period.dart';
import '../../providers/report_provider.dart';
import '../../repositories/report_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/report/income_card.dart';
import '../../widgets/report/occupancy_card.dart';
import '../../widgets/report/occupancy_table.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/main_header.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import 'range_sheet.dart';

/// Ekran 21: Raporlar.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  /// Seçim penceresi kapatılınca `null` döner; bütün sahaların değeri bu yüzden 0'dır.
  static const _allPitches = SelectOption(0, 'Bütün sahalar');

  late final _report = ReportProvider(ReportRepository(context.read<ApiClient>()));

  @override
  void initState() {
    super.initState();
    _report.load();
  }

  @override
  void dispose() {
    _report.dispose();
    super.dispose();
  }

  Future<void> _selectPitch(List<ReportPitch> pitches) async {
    final id = await showSelectSheet(
      context,
      'Saha seç',
      () => [_allPitches, for (final pitch in pitches) SelectOption(pitch.id, pitch.name)],
      selected: _report.pitchId ?? _allPitches.value,
    );
    if (id == null || !mounted) return;
    _report.selectPitch(id == _allPitches.value ? null : id);
  }

  Future<void> _selectPeriod() async {
    final option = await showSelectSheet(
      context,
      'Tarih seç',
      () => [for (final option in PeriodOption.values) SelectOption(option, option.label)],
      selected: _report.period.option,
    );
    if (option == null || !mounted) return;
    if (option != PeriodOption.custom) return _report.selectPeriod(ReportPeriod(option));

    final range = await showRangeSheet(context, _report.period.days(Formats.today()));
    if (range != null && mounted) _report.selectPeriod(ReportPeriod.custom(range));
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _report.refresh,
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          const MainHeader('Raporlar'),
          Expanded(
            child: ListenableBuilder(
              listenable: _report,
              builder: (_, _) => CustomScrollView(slivers: [?_fields(), _content()]),
            ),
          ),
        ],
      ),
    ),
  );

  /// Saha ve tarih; yüklenirken ve hatada da yerinde kalır. Sahası olmayan işletmede
  /// yoktur.
  Widget? _fields() {
    final pitches = _report.pitches;
    if (pitches != null && pitches.isEmpty) return null;
    final period = SelectField('Tarih', _periodText, _selectPeriod);
    return SliverToBoxAdapter(
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: pitches != null && pitches.length == 1
              ? period
              : FieldPair(
                  SelectField(
                    'Saha',
                    _pitchName,
                    pitches == null ? null : () => _selectPitch(pitches),
                  ),
                  period,
                ),
        ),
      ),
    );
  }

  String get _pitchName =>
      _report.pitches?.where((pitch) => pitch.id == _report.pitchId).firstOrNull?.name ??
      _allPitches.label;

  String get _periodText {
    final period = _report.period;
    if (period.option != PeriodOption.custom) return period.option.label;
    final today = Formats.today();
    final days = period.days(today);
    return Formats.dayRange(days.first, days.end, today: today);
  }

  Widget _content() {
    final content = StateBuilder(
      _report,
      const _Parts([
        SkeletonBox(double.infinity, 112, 14),
        _SkeletonTitle(70),
        SkeletonBox(double.infinity, 166, 14),
        _SkeletonTitle(210),
        SkeletonBox(double.infinity, 420, 14),
      ]),
      _empty(),
      (_, report) => ContentWidth(child: _parts(report)),
    );
    return switch (_report.state) {
      LoadingState() || DataState() => SliverToBoxAdapter(child: content),
      ErrorState() || EmptyState() => SliverFillRemaining(hasScrollBody: false, child: content),
    };
  }

  Widget _empty() => _report.pitches?.isEmpty ?? false
      ? const StatusView(
          LucideIcons.chartColumn,
          'Henüz sahan yok',
          'Saha ekleyip rezervasyon alınca doluluk ve gelir burada görünür.',
        )
      : const StatusView(
          LucideIcons.chartColumn,
          'Bu aralıkta veri yok',
          'Saha bu tarihlerde açık değildi. Başka bir tarih veya saha seç.',
        );

  Widget _parts(Report report) => _Parts([
    OccupancyCard(report.occupancyPercent!, _occupancyNote(report)),
    const SectionTitle('Gelir'),
    IncomeCard([
      IncomeItem(
        'Uygulama',
        '${Formats.count(report.appBookings)} rezervasyon, iadeler düşülmüş',
        report.appIncome,
      ),
      IncomeItem(
        'Telefon',
        '${Formats.count(report.phoneBookings)} rezervasyon, tesiste ödenir',
        report.phoneIncome,
      ),
    ], report.totalIncome),
    const NoteText('Gelir, ödemenin değil maçın tarihine yazılır.'),
    const SectionTitle('Gün ve saate göre doluluk', trailing: 'yüzde'),
    OccupancyTable(report.occupancy),
  ]);

  /// "339 açık saatin 184'ü doldu. 4 kapatılmış saat sayılmadı."
  static String _occupancyNote(Report report) {
    final booked = report.bookedHours == 0
        ? 'hiçbiri dolmadı'
        : '${Formats.countOf(report.bookedHours)} doldu';
    return [
      '${Formats.count(report.openHours)} açık saatin $booked.',
      if (report.closedHours > 0) '${Formats.count(report.closedHours)} kapatılmış saat sayılmadı.',
    ].join(' ');
  }
}

/// Alanların altındaki kartlar veya onların iskeleti.
class _Parts extends StatelessWidget {
  const _Parts(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, PartSpacing.defaultGap, 18, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PartSpacing.defaultGap,
      children: children,
    ),
  );
}

/// Bölüm başlığının iskeleti.
class _SkeletonTitle extends StatelessWidget {
  const _SkeletonTitle(this.width);

  final double width;

  @override
  Widget build(BuildContext context) =>
      Align(alignment: Alignment.centerLeft, child: SkeletonBox(width, 22, 6));
}
