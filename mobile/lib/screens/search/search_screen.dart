import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/paged_provider.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/pitch_card_data.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/pitch_search_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/discovery_repository.dart';
import '../../repositories/favorite_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/card_subtitle.dart';
import '../../widgets/cards/card_title.dart';
import '../../widgets/cards/pitch_card.dart';
import '../../widgets/cards/rating_line.dart';
import '../../widgets/fields/filter_chips.dart';
import '../../widgets/fields/search_field.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/pinned_top.dart';
import '../../widgets/pitch/favorite_pitch_card.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/main_header.dart';
import '../../widgets/text/note_text.dart';
import 'filter_sheet.dart';

/// Ekran 7: Saha arama. Favorilerim sekmesi yalnız oyuncuda vardır (FR-24).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _side = 18.0;
  static const _gap = 10.0;
  static const _underHeader = 16.0;

  /// Kısa ekranda kartlara kalan en az yer.
  static const _minListHeight = 120.0;

  late final ApiClient _api = context.read();
  late final _search = PitchSearchProvider(DiscoveryRepository(_api));

  /// Sekme ilk seçilince oluşur.
  FavoritesProvider? _favorites;
  bool _showsFavorites = false;

  late final bool _isPlayer = Visitor.of(context.read<SessionProvider>().user) == Visitor.player;
  final _query = TextEditingController();

  PagedProvider<PitchCardData> get _selected => _showsFavorites ? _favorites! : _search;

  @override
  void initState() {
    super.initState();
    _search.load();
    _query.addListener(() => _search.searchChanged(_query.text));
  }

  @override
  void dispose() {
    _query.dispose();
    _search.dispose();
    _favorites?.dispose();
    super.dispose();
  }

  /// İlk seçilişte yükler, sonrakilerde ekrandaki liste dururken yeniler.
  void _selectTab(int index) {
    setState(() {
      _showsFavorites = index == 1;
      if (_showsFavorites) _favorites ??= FavoritesProvider(FavoriteRepository(_api));
    });
    _selected.refresh();
  }

  Future<void> _openFilter() async {
    _closeKeyboard();
    final filter = await showFilterSheet(context, _search.filter);
    if (filter != null && mounted) _search.apply(filter, _query.text);
  }

  /// Seçili tarih ve saat sayfaya geçer; favoriden açılan sayfaya geçmez.
  void _openPitch(PitchCardData pitch) {
    _closeKeyboard();
    final filter = _search.filter;
    context.push(
      _showsFavorites
          ? AppRoutes.pitch(pitch.id)
          : AppRoutes.pitch(pitch.id, date: filter.date, hour: filter.hour),
    );
  }

  Future<void> _removeFavorite(int id) async {
    try {
      await _favorites!.removeFavorite(id);
    } on AppError catch (error) {
      if (mounted) AppStrip.error(context, error, onRetry: () => _removeFavorite(id));
    }
  }

  void _closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: () => _selected.refresh(),
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: PinnedTop(
        minHeight: _minListHeight,
        top: [
          const MainHeader('Sahalar'),
          if (_isPlayer)
            AppTabs(const ['Tüm sahalar', 'Favorilerim'], _showsFavorites ? 1 : 0, _selectTab),
          if (!_showsFavorites) _searchPart(),
        ],
        child: StateBuilder(
          _selected,
          _skeleton(),
          _empty(),
          (_, _) => PagedList(_selected, (pitch, _) => _card(pitch), top: _aboveCards),
        ),
      ),
    ),
  );

  /// Arama alanı varken kartlar ona, yokken sekmelere uzaklığını korur.
  double get _aboveCards => _showsFavorites ? _underHeader : _gap;

  Widget _searchPart() => ContentWidth(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(_side, _underHeader, _side, 0),
      child: ListenableBuilder(
        listenable: _search,
        builder: (_, _) {
          final chips = _search.filter.chips;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              SearchField(
                _query,
                'Saha veya işletme adı',
                onFilter: _openFilter,
                filterCount: chips.length,
              ),
              if (chips.isNotEmpty)
                FilterChips([
                  for (final (:text, :rest) in chips)
                    FilterItem(text, () => _search.apply(rest, _query.text)),
                ]),
              if (_search.state case DataState(:final data) when _search.narrowed)
                NoteText('${Formats.count(data.totalItems)} saha bulundu'),
            ],
          );
        },
      ),
    ),
  );

  Widget _skeleton() => Padding(
    padding: EdgeInsets.fromLTRB(_side, _aboveCards, _side, 0),
    child: const Column(
      spacing: _gap,
      children: [
        SkeletonCard(SkeletonCardKind.pitch),
        SkeletonCard(SkeletonCardKind.pitch),
        SkeletonCard(SkeletonCardKind.pitch),
        SkeletonCard(SkeletonCardKind.pitch),
      ],
    ),
  );

  Widget _empty() => _showsFavorites
      ? const StatusView(
          LucideIcons.heart,
          'Henüz favori sahan yok',
          'Saha sayfasındaki kalp simgesiyle sahayı buraya eklersin.',
        )
      : const StatusView(
          LucideIcons.searchX,
          'Uygun saha bulunamadı',
          'Aramayı veya filtreleri değiştirip yeniden dene.',
        );

  Widget _card(PitchCardData pitch) {
    final photoId = pitch.coverPhotoId;
    final photoUrl = photoId == null ? null : _api.photoUrl(photoId, thumbnail: true);
    final subtitle = '${pitch.name} · ${pitch.districtName}';
    final rating = RatingLine(pitch.averageRating, pitch.reviewCount);
    final priceText = _priceOf(pitch);
    final price = priceText == null ? null : Text(priceText);
    void open() => _openPitch(pitch);

    if (!_showsFavorites) {
      return PitchCard(
        photoUrl,
        [CardTitle(pitch.businessName), CardSubtitle(subtitle), rating],
        bottom: price,
        onTap: open,
      );
    }
    void remove() => _removeFavorite(pitch.id);
    return pitch.visible
        ? FavoritePitchCard(
            photoUrl,
            pitch.businessName,
            subtitle,
            rating: rating,
            price: price,
            onRemove: remove,
            onTap: open,
          )
        : FavoritePitchCard.hidden(photoUrl, pitch.businessName, subtitle, onRemove: remove);
  }

  /// Seçili saatin fiyatı, saat seçili değilse sahanın fiyat aralığı.
  String? _priceOf(PitchCardData pitch) {
    if ((_search.filter.hour, pitch.slotPrice) case (final hour?, final price?)) {
      return '${Formats.hour(hour)} · ${Formats.money(price)}';
    }
    return switch ((pitch.lowestPrice, pitch.highestPrice)) {
      (final lowest?, final highest?) when lowest == highest => Formats.money(lowest),
      (final lowest?, final highest?) => Formats.moneyRange(lowest, highest),
      _ => null,
    };
  }
}
