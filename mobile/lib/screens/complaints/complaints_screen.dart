import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/complaint.dart';
import '../../providers/complaints_provider.dart';
import '../../providers/menu_badge_provider.dart';
import '../../repositories/complaint_admin_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/complaint_card.dart';
import '../../widgets/fields/filter_chips.dart';
import '../../widgets/fields/filter_row.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/pinned_top.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/main_header.dart';
import 'complaint_detail_sheet.dart';
import 'complaint_texts.dart';

/// Tür filtresi. "Bütün türler" de bir seçenektir; pencerenin `null` döndürmesi seçim
/// yapılmadığını söyler.
enum ComplaintFilter {
  all(null),
  review(ComplaintType.review),
  reply(ComplaintType.reply),
  ad(ComplaintType.ad);

  const ComplaintFilter(this.type);

  final ComplaintType? type;

  String get label => type?.label ?? 'Bütün türler';
}

/// Ekran 24: Şikâyetler (FR-63).
class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  static const _side = 18.0;
  static const _gap = 10.0;
  static const _underTabs = 16.0;

  /// Kısa ekranda kartlara kalan en az yer.
  static const _minListHeight = 120.0;

  late final _admin = ComplaintAdminRepository(context.read<ApiClient>());
  late final ComplaintsProvider _complaints;

  @override
  void initState() {
    super.initState();
    _complaints = ComplaintsProvider(_admin)..refresh();
  }

  @override
  void dispose() {
    _complaints.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final filter = await showSelectSheet(
      context,
      'Türe göre filtrele',
      () => [for (final filter in ComplaintFilter.values) SelectOption(filter, filter.label)],
      selected: ComplaintFilter.values.firstWhere((filter) => filter.type == _complaints.type),
    );
    if (filter != null && mounted) _complaints.filter(filter.type);
  }

  Future<void> _open(ComplaintSummary complaint) async {
    final action = await showComplaintDetailSheet(context, _admin, complaint);
    if (!mounted) return;
    switch (action) {
      case RemoveCard(:final message):
        _removeCards({complaint.id}, message);
      case AskRemoval(:final complaint, :final rejectFailed):
        await _askRemoval(complaint, failed: rejectFailed);
      case RefreshList():
        _refresh();
      case null:
        break;
    }
  }

  /// İçeriği onay alıp kaldırır. [failed], listeyi eskitmiş olabilecek bir hata olduğunu
  /// söyler.
  Future<void> _askRemoval(ComplaintDetail complaint, {required bool failed}) async {
    final ComplaintDetail(:id, :type) = complaint;
    var closedIds = {id};
    var message = ComplaintTexts.alreadyResolved;
    final done = await showConfirmSheet(
      context,
      ComplaintTexts.removalTitle(type),
      ComplaintTexts.removalText(complaint),
      ComplaintTexts.remove(type),
      'Vazgeç',
      () async {
        try {
          closedIds = await _admin.removeContent(id);
          message = ComplaintTexts.removed(type, closedIds.length);
        } on AppError catch (error) {
          if (!error.hasCode(ComplaintAdminRepository.alreadyResolved)) {
            failed = true;
            rethrow;
          }
        }
        return true;
      },
    );
    if (!mounted) return;
    if (done) {
      _removeCards(closedIds, message);
    } else if (failed) {
      _refresh();
    }
  }

  void _removeCards(Set<int> ids, String? message) {
    _complaints.removePending(ids);
    _refreshBadge();
    if (message != null) AppStrip.info(context, message);
  }

  void _refresh() {
    _complaints.refresh();
    _refreshBadge();
  }

  void _refreshBadge() => context.read<MenuBadgeProvider>().refresh();

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: () => _complaints.refresh(),
    child: ListenableBuilder(
      listenable: _complaints,
      builder: (_, _) {
        final list = _complaints.selected;
        return Scaffold(
          backgroundColor: context.colors.listBackground,
          body: PinnedTop(
            minHeight: _minListHeight,
            top: [
              const MainHeader('Şikâyetler'),
              AppTabs(
                const ['Bekleyen', 'Sonuçlanan'],
                list.status.index,
                (index) => _complaints.select(ComplaintStatus.values[index]),
              ),
              _filterPart(list),
            ],
            child: StateBuilder(
              list,
              const _Skeleton(),
              _empty(list.status),
              (_, _) => PagedList(
                list,
                (complaint, _) =>
                    ComplaintCard(complaint, today: Formats.today(), onTap: () => _open(complaint)),
                top: _gap,
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _filterPart(ComplaintListProvider list) => ContentWidth(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(_side, _underTabs, _side, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          ListenableBuilder(
            listenable: list,
            builder: (_, _) => FilterRow(_noteOf(list), _openFilter, _filtered ? 1 : 0),
          ),
          if (_complaints.type case final type?)
            FilterChips([FilterItem(type.label, () => _complaints.filter(null))]),
        ],
      ),
    ),
  );

  bool get _filtered => _complaints.type != null;

  /// Listeye uyan bütün şikâyetlerin sayısı; liste dolu değilken boştur.
  String _noteOf(ComplaintListProvider list) => switch (list.state) {
    DataState(:final data) => '${Formats.count(data.totalItems)} ${_countedAs(list.status)}',
    _ => '',
  };

  String _countedAs(ComplaintStatus status) => switch (status) {
    _ when _filtered => 'şikâyet bulundu',
    ComplaintStatus.pending => 'bekleyen şikâyet',
    ComplaintStatus.resolved => 'sonuçlanan şikâyet',
  };

  Widget _empty(ComplaintStatus status) => switch (status) {
    _ when _filtered => const StatusView(
      LucideIcons.searchX,
      'Uygun şikâyet bulunamadı',
      'Filtreyi değiştirip yeniden dene.',
    ),
    ComplaintStatus.pending => const StatusView(
      LucideIcons.flag,
      'Bekleyen şikâyet yok',
      'Yeni şikâyetler burada görünür.',
    ),
    ComplaintStatus.resolved => const StatusView(
      LucideIcons.flag,
      'Henüz sonuçlanan şikâyet yok',
      'Kapattığın şikâyetler burada görünür.',
    ),
  };
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 10, 18, 0),
    child: Column(
      spacing: 10,
      children: [
        SkeletonCard(SkeletonCardKind.complaint),
        SkeletonCard(SkeletonCardKind.complaint),
        SkeletonCard(SkeletonCardKind.complaint),
        SkeletonCard(SkeletonCardKind.complaint),
      ],
    ),
  );
}
