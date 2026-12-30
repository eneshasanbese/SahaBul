import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/paged_provider.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/ad.dart';
import '../../models/join_request_summary.dart';
import '../../providers/ads_provider.dart';
import '../../repositories/ad_repository.dart';
import '../../repositories/join_request_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/cards/ad_tags.dart';
import '../../widgets/cards/join_request_card.dart';
import '../../widgets/cards/player_ad_card.dart';
import '../../widgets/fields/filter_chips.dart';
import '../../widgets/fields/filter_row.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/pinned_top.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/main_header.dart';
import 'ad_filter_sheet.dart';

enum _Tab {
  all('Tüm ilanlar'),
  myAds('İlanlarım'),
  myRequests('İsteklerim');

  const _Tab(this.label);

  final String label;
}

/// Ekran 13: İlanlar (FR-50, FR-73).
class AdsScreen extends StatefulWidget {
  const AdsScreen({super.key});

  @override
  State<AdsScreen> createState() => _AdsScreenState();
}

class _AdsScreenState extends State<AdsScreen> {
  static const _side = 18.0;
  static const _gap = 10.0;
  static const _underTabs = 16.0;

  /// Kısa ekranda kartlara kalan en az yer.
  static const _minListHeight = 120.0;

  late final AdSearchProvider _search;
  late final MyAdsProvider _myAds;
  late final MyRequestsProvider _myRequests;
  _Tab _tab = _Tab.all;

  PagedProvider<Object> get _selected => switch (_tab) {
    _Tab.all => _search,
    _Tab.myAds => _myAds,
    _Tab.myRequests => _myRequests,
  };

  @override
  void initState() {
    super.initState();
    final api = context.read<ApiClient>();
    final ads = AdRepository(api);
    _search = AdSearchProvider(ads)..load();
    _myAds = MyAdsProvider(ads);
    _myRequests = MyRequestsProvider(JoinRequestRepository(api));
  }

  @override
  void dispose() {
    _search.dispose();
    _myAds.dispose();
    _myRequests.dispose();
    super.dispose();
  }

  /// İlk seçilişte yükler, sonrakilerde ekrandaki liste dururken yeniler.
  void _selectTab(int index) {
    setState(() => _tab = _Tab.values[index]);
    _selected.refresh();
  }

  Future<void> _openFilter() async {
    final filter = await showAdFilterSheet(context, _search.filter);
    if (filter != null && mounted) _search.apply(filter);
  }

  void _openAd(int id) => context.push(AppRoutes.ad(id));

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: () => _selected.refresh(),
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: PinnedTop(
        minHeight: _minListHeight,
        top: [
          const MainHeader('İlanlar'),
          AppTabs([for (final tab in _Tab.values) tab.label], _tab.index, _selectTab),
          if (_tab == _Tab.all) _filterPart(),
        ],
        child: StateBuilder(
          _selected,
          _skeleton(),
          // Yazısı filtreye göre değişir.
          ListenableBuilder(listenable: _search, builder: (_, _) => _empty()),
          (_, _) => _list(),
        ),
      ),
    ),
  );

  /// Filtre satırı varken kartlar ona, yokken sekmelere uzaklığını korur.
  double get _aboveCards => _tab == _Tab.all ? _gap : _underTabs;

  Widget _filterPart() => ContentWidth(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(_side, _underTabs, _side, 0),
      child: ListenableBuilder(
        listenable: _search,
        builder: (_, _) {
          final chips = _search.filter.chips;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              FilterRow(_note, _openFilter, chips.length),
              if (chips.isNotEmpty)
                FilterChips([
                  for (final (:text, :rest) in chips) FilterItem(text, () => _search.apply(rest)),
                ]),
            ],
          );
        },
      ),
    ),
  );

  /// Listeye uyan bütün ilanların sayısı; liste dolu değilken boştur.
  String get _note => switch (_search.state) {
    DataState(:final data) =>
      '${Formats.count(data.totalItems)} ${_filtered ? 'ilan bulundu' : 'açık ilan'}',
    _ => '',
  };

  bool get _filtered => _search.filter.query.isNotEmpty;

  Widget _list() => switch (_tab) {
    _Tab.all => PagedList(_search, (ad, _) => _adCard(ad), top: _aboveCards),
    _Tab.myAds => PagedList(_myAds, (ad, _) => _adCard(ad, mine: true), top: _aboveCards),
    _Tab.myRequests => PagedList(
      _myRequests,
      (request, _) => _requestCard(request),
      top: _aboveCards,
    ),
  };

  Widget _adCard(AdSummary ad, {bool mine = false}) => PlayerAdCard(
    Formats.turkey(ad.startsAt),
    ad.businessName,
    '${ad.pitchName} · ${ad.districtName}',
    [
      for (final row in ad.positions)
        AdCardRow(row.position.label, row.level.label, row.openCount, row.feePerPerson),
    ],
    tag: mine ? adTag(ad.status) : null,
    trailing: switch (ad.pendingRequestCount) {
      null || 0 => null,
      final count => _RequestCount(count),
    },
    onTap: () => _openAd(ad.id),
  );

  Widget _requestCard(JoinRequestSummary request) => JoinRequestCard(
    Formats.turkey(request.startsAt),
    request.businessName,
    '${request.pitchName} · ${request.districtName}',
    request.position.label,
    request.level.label,
    requestTag(request.status, matchCancelled: request.matchCancelled),
    onTap: () => _openAd(request.adId),
  );

  Widget _skeleton() => Padding(
    padding: EdgeInsets.fromLTRB(_side, _aboveCards, _side, 0),
    child: const Column(
      spacing: _gap,
      children: [
        SkeletonCard(SkeletonCardKind.playerAd),
        SkeletonCard(SkeletonCardKind.playerAd),
        SkeletonCard(SkeletonCardKind.playerAd),
        SkeletonCard(SkeletonCardKind.playerAd),
      ],
    ),
  );

  Widget _empty() => switch (_tab) {
    _Tab.all when _filtered => const StatusView(
      LucideIcons.searchX,
      'Uygun ilan bulunamadı',
      'Filtreleri değiştirip yeniden dene.',
    ),
    _Tab.all => const StatusView(
      LucideIcons.users,
      'Şu an açık ilan yok',
      'Yeni ilanlar açıldıkça burada görünür.',
    ),
    _Tab.myAds => const StatusView(
      LucideIcons.users,
      'Henüz ilan açmadın',
      'Kesinleşmiş bir rezervasyonun ayrıntısından oyuncu arayabilirsin.',
    ),
    _Tab.myRequests => const StatusView(
      LucideIcons.userPlus,
      'Henüz istek göndermedin',
      "Tüm ilanlar'dan bir maça katılma isteği gönderebilirsin.",
    ),
  };
}

/// İlanımda cevap bekleyen istek sayısı.
class _RequestCount extends StatelessWidget {
  const _RequestCount(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Text(
    '${Formats.count(count)} istek',
    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.link),
  );
}
