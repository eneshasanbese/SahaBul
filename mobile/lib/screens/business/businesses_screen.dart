import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/debouncer.dart';
import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/business.dart';
import '../../models/business_summary.dart';
import '../../providers/businesses_provider.dart';
import '../../providers/menu_badge_provider.dart';
import '../../repositories/business_admin_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/business/business_card.dart';
import '../../widgets/cards/status_tag.dart';
import '../../widgets/fields/search_field.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/main_header.dart';
import '../../widgets/text/note_text.dart';
import 'business_sheets.dart';

/// Ekran 22: İşletmeler.
class BusinessesScreen extends StatefulWidget {
  const BusinessesScreen({super.key});

  @override
  State<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends State<BusinessesScreen> {
  static const _gap = 10.0;
  static const _underTabs = 16.0;

  late final _businesses = BusinessAdminRepository(context.read<ApiClient>());
  late final _pending = BusinessesProvider(_businesses, BusinessStatus.pending);
  late final _approved = BusinessesProvider(_businesses, BusinessStatus.approved);
  late final _rejected = BusinessesProvider(_businesses, BusinessStatus.rejected);
  late final _tabs = [_pending, _approved, _rejected];
  late BusinessesProvider _selected = _pending;

  final _query = TextEditingController();
  final _debouncer = Debouncer();

  @override
  void initState() {
    super.initState();
    _selected.load();
    _query.addListener(() => _debouncer.run(() => _approved.search(_query.text)));
  }

  @override
  void dispose() {
    _debouncer.cancel();
    _query.dispose();
    for (final tab in _tabs) {
      tab.dispose();
    }
    super.dispose();
  }

  /// İlk seçilişte yükler, sonrakilerde ekrandaki liste dururken yeniler.
  void _select(int index) {
    setState(() => _selected = _tabs[index]);
    _selected.refresh();
  }

  Future<void> _open(BusinessSummary business) async {
    final list = _selected;
    // Yoksa pencere kapanınca arama alanının klavyesi geri gelir.
    FocusManager.instance.primaryFocus?.unfocus();
    final (:action, :outdated) = await showBusinessSheet(
      context,
      _businesses,
      business,
      list.status,
    );
    if (!mounted) return;

    var decided = false;
    switch (action) {
      case BusinessAction.approve || BusinessAction.reject:
        decided = await _decide(list, business, approve: action == BusinessAction.approve);
      case BusinessAction.openCalendar:
        context.push(AppRoutes.businessCalendar(business.id));
      case null:
        break;
    }
    if (outdated && !decided && mounted) {
      list.refresh();
      _refreshBadge();
    }
  }

  /// Karar penceresini açar; vazgeçilirse `false` döndürür.
  Future<bool> _decide(
    BusinessesProvider list,
    BusinessSummary business, {
    required bool approve,
  }) async {
    final BusinessSummary(:id, :name) = business;
    var accepted = true;
    final decided = approve
        ? await showApproveSheet(context, name, () async => accepted = await list.approve(id))
        : await showRejectSheet(
            context,
            name,
            (reason) async => accepted = await list.reject(id, reason),
          );
    if (!decided || !mounted) return false;

    _refreshBadge();
    AppStrip.info(context, switch (accepted) {
      false => 'Bu başvuru zaten sonuçlanmış.',
      true => approve ? '$name onaylandı.' : '$name reddedildi.',
    });
    return true;
  }

  void _refreshBadge() => context.read<MenuBadgeProvider>().refresh();

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: () => _selected.refresh(),
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          const MainHeader('İşletmeler'),
          AppTabs(const ['Bekleyen', 'Onaylı', 'Reddedilen'], _tabs.indexOf(_selected), _select),
          if (_selected == _approved) _search(),
          Expanded(
            child: StateBuilder(
              _selected,
              _skeleton(),
              // Arama değişince bu ekran yeniden çizilmez; boş yazı o an seçilir.
              Builder(builder: (_) => _empty()),
              (_, _) => PagedList(_selected, (business, _) => _card(business), top: _aboveCards),
            ),
          ),
        ],
      ),
    ),
  );

  /// Arama alanı varken kartlar ona, yokken sekmelere uzaklığını korur.
  double get _aboveCards => _selected == _approved ? _gap : _underTabs;

  Widget _search() => ContentWidth(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, _underTabs, 18, 0),
      child: ListenableBuilder(
        listenable: _approved,
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            SearchField(_query, 'İşletme adı'),
            if (_approved.state case DataState(:final data) when _approved.searching)
              NoteText('${Formats.count(data.totalItems)} işletme bulundu'),
          ],
        ),
      ),
    ),
  );

  Widget _skeleton() => Padding(
    padding: EdgeInsets.fromLTRB(18, _aboveCards, 18, 0),
    child: const Column(
      spacing: _gap,
      children: [
        SkeletonCard(SkeletonCardKind.business),
        SkeletonCard(SkeletonCardKind.business),
        SkeletonCard(SkeletonCardKind.business),
        SkeletonCard(SkeletonCardKind.business),
      ],
    ),
  );

  Widget _empty() => switch (_selected.status) {
    BusinessStatus.approved when _selected.searching => const StatusView(
      LucideIcons.searchX,
      'İşletme bulunamadı',
      'Adı kontrol edip yeniden ara.',
    ),
    BusinessStatus.approved => const StatusView(
      LucideIcons.store,
      'Henüz onaylı işletme yok',
      'Onayladığın işletmeler burada görünür.',
    ),
    BusinessStatus.rejected => const StatusView(
      LucideIcons.store,
      'Reddedilen başvuru yok',
      'Reddettiğin başvurular burada görünür.',
    ),
    _ => const StatusView(
      LucideIcons.store,
      'Bekleyen başvuru yok',
      'Yeni başvurular burada görünür.',
    ),
  };

  Widget _card(BusinessSummary business) {
    final (detail, tag) = switch (_selected.status) {
      BusinessStatus.approved => (
        business.pitchCount == 0 ? 'Henüz saha yok' : '${business.pitchCount} saha',
        business.ownerSuspended ? 'Sahibi askıda' : null,
      ),
      BusinessStatus.rejected => (_date(business.decidedAt ?? business.submittedAt), 'Reddedildi'),
      _ => (_date(business.submittedAt), null),
    };
    return BusinessCard(
      business.name,
      '${business.districtName}, ${business.provinceName}',
      '${business.ownerName} · $detail',
      tag: tag == null ? null : StatusTag(tag, StatusTone.negative),
      onTap: () => _open(business),
    );
  }

  String _date(DateTime time) => Formats.date(Formats.turkey(time), today: Formats.today());
}
