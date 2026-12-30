import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/map_link.dart';
import '../../core/pitch_text.dart';
import '../../core/routing/app_routes.dart';
import '../../core/view_state.dart';
import '../../models/day_slots.dart';
import '../../models/pitch_page.dart';
import '../../models/pitch_review.dart';
import '../../providers/day_slots_provider.dart';
import '../../providers/pitch_page_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../repositories/discovery_repository.dart';
import '../../repositories/favorite_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/bars/bottom_panel.dart';
import '../../widgets/bars/selection_bar.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/rating_summary.dart';
import '../../widgets/cards/reply_tile.dart';
import '../../widgets/cards/review_card.dart';
import '../../widgets/fields/error_text.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/pitch/address_card.dart';
import '../../widgets/pitch/favorite_button.dart';
import '../../widgets/pitch/feature_tag.dart';
import '../../widgets/pitch/photo_header.dart';
import '../../widgets/pitch/price_card.dart';
import '../../widgets/pitch/rating_link.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/error_view.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/centered_line.dart';
import '../../widgets/text/detail_title.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/plain_text.dart';
import '../../widgets/text/section_title.dart';
import '../../widgets/text/text_link.dart';
import 'login_sheet.dart';
import 'slot_section.dart';

/// Ekran 8: Saha sayfası ve saat seçimi.
class PitchPageScreen extends StatefulWidget {
  const PitchPageScreen(this.pitchId, {super.key, this.date, this.hour});

  final int pitchId;

  /// Seçili açılacak gün ve saat; verilmezse bugün açılır.
  final DateTime? date;
  final int? hour;

  @override
  State<PitchPageScreen> createState() => _PitchPageScreenState();
}

class _PitchPageScreenState extends State<PitchPageScreen> {
  static const _side = 18.0;

  late final _api = context.read<ApiClient>();
  late final _discovery = DiscoveryRepository(_api);
  late final _page = PitchPageProvider(_discovery, FavoriteRepository(_api), widget.pitchId);
  late final _slots = DaySlotsProvider(
    _discovery,
    BookingRepository(_api),
    widget.pitchId,
    date: widget.date,
    hour: widget.hour,
  );
  late final _changes = Listenable.merge([_page, _slots]);
  late final Visitor _visitor = Visitor.of(context.read<SessionProvider>().user);
  late final AppLifecycleListener _lifecycle;
  final _scroll = ScrollController();

  bool get _isPlayer => _visitor == Visitor.player;

  @override
  void initState() {
    super.initState();
    _page.load();
    _slots.load();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    _page.dispose();
    _slots.dispose();
    super.dispose();
  }

  /// Ayırma sürerken yenilenmez: oyuncunun kendi ayırdığı saat dolu görünürdü.
  void _refresh() {
    if (_slots.holding) return;
    _page.refresh();
    _slots.refresh();
  }

  /// Saha yayından kalkmışsa sayfanın yerine bunu yazar, değilse şerit çıkarır.
  void _showError(AppError error, VoidCallback onRetry) {
    if (!mounted) return;
    if (error.notFound) {
      _page.setError(error);
    } else {
      AppStrip.error(context, error, onRetry: onRetry);
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      await _page.toggleFavorite();
    } on AppError catch (error) {
      _showError(error, _toggleFavorite);
    }
  }

  void _reserve(BookableSlot slot) => _isPlayer ? _hold(slot) : _askLogin(slot);

  Future<void> _hold(BookableSlot slot) async {
    try {
      final hold = await _slots.hold(slot);
      if (hold == null || !mounted) return;
      context.push(AppRoutes.payment(hold.id), extra: hold);
    } on AppError catch (error) {
      _showError(error, () => _hold(_slots.selected ?? slot));
    }
  }

  /// Girişten sonra aynı gün ve saat seçili gelir; vazgeçilirse sayfa yerinde durur.
  Future<void> _askLogin(BookableSlot slot) async {
    final returnTo = AppRoutes.pitch(widget.pitchId, date: slot.turkeyStart, hour: slot.hour);
    final location = await showLoginSheet(context, returnTo: returnTo);
    if (location != null && mounted) context.push(location);
  }

  Future<void> _openMap(PitchPage pitch) async {
    final opened = await MapLink.open(
      '${pitch.address}, ${pitch.districtName}, ${pitch.provinceName}',
    );
    if (!opened && mounted) AppStrip.info(context, 'Harita açılamadı.');
  }

  void _openReviews() => context.push(AppRoutes.pitchReviews(widget.pitchId));

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _refresh,
    child: ListenableBuilder(
      listenable: _changes,
      builder: (_, _) => PopScope(
        canPop: !_slots.holding,
        child: Scaffold(body: _body(), bottomNavigationBar: _bottomBar()),
      ),
    ),
  );

  /// Sahanın yayında olmadığı saatlerden de anlaşılabilir.
  bool get _notPublished => [_page.state, _slots.state].any(
    (state) => switch (state) {
      ErrorState(:final error) => error.notFound,
      _ => false,
    },
  );

  Widget _body() {
    if (_notPublished) {
      return _withoutPhoto(
        const StatusView(
          LucideIcons.landPlot,
          'Saha şu an yayında değil',
          'Başka bir saha seçebilirsin.',
        ),
      );
    }
    return switch (_page.state) {
      LoadingState() || EmptyState() => const _Skeleton(),
      ErrorState(:final error) => _withoutPhoto(ErrorView(error, _refresh)),
      DataState(:final data) => _content(data),
    };
  }

  Widget _withoutPhoto(Widget view) => Column(
    children: [
      const InnerHeader(''),
      Expanded(child: view),
    ],
  );

  Widget? _bottomBar() {
    if (_notPublished || _page.state is! DataState) return null;
    if (_slots.holdError case final error?) return BottomPanel(child: ErrorText(error));
    final slot = _slots.selected;
    if (slot == null) return null;
    return SelectionBar(
      Text('${Formats.dayDate(slot.turkeyStart)} · ${Formats.hourRange(slot.hour)}'),
      Formats.money(slot.price),
      PrimaryButton('Saati ayır', () => _reserve(slot), busy: _slots.holding),
    );
  }

  Widget _content(PitchPage pitch) => Stack(
    children: [
      SingleChildScrollView(
        controller: _scroll,
        child: Column(
          children: [
            PhotoHeader(
              [for (final id in pitch.photoIds) _api.photoUrl(id)],
              favorite: _page.favorite,
              onFavorite: _isPlayer ? _toggleFavorite : null,
            ),
            _parts(top: 16, _aboutPitch(pitch)),
            const SizedBox(height: PartSpacing.defaultGap),
            SlotSection(_slots, side: _side),
            _parts(
              top: PartSpacing.defaultGap,
              bottom: 18 + MediaQuery.paddingOf(context).bottom,
              _reviews(pitch),
            ),
          ],
        ),
      ),
      // Yalnız başlık yeniden çizilir; sayfa kaydırılınca içerik yerinden oynamaz.
      ListenableBuilder(
        listenable: _scroll,
        builder: (_, header) => _scroll.hasClients && _scroll.offset >= PhotoHeader.height
            ? header!
            : const SizedBox.shrink(),
        child: InnerHeader(
          pitch.businessName,
          trailing: _isPlayer
              ? FavoriteButton(_toggleFavorite, favorite: _page.favorite, size: 22, area: 40)
              : null,
        ),
      ),
    ],
  );

  Widget _parts(List<Widget> children, {required double top, double bottom = 0}) => ContentWidth(
    child: Padding(
      padding: EdgeInsets.fromLTRB(_side, top, _side, bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PartSpacing.defaultGap,
        children: children,
      ),
    ),
  );

  List<Widget> _aboutPitch(PitchPage pitch) => [
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 7,
      children: [
        DetailTitle(
          pitch.businessName,
          '${pitch.name} · ${pitch.districtName}, ${pitch.provinceName}',
        ),
        RatingLink(pitch.averageRating, pitch.reviewCount, _openReviews),
      ],
    ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FeatureTag(
          pitch.covered ? LucideIcons.warehouse : LucideIcons.sun,
          PitchText.type(covered: pitch.covered),
        ),
        FeatureTag(LucideIcons.users, PitchText.players(pitch.playersPerSide)),
        if (pitch.hasShower) const FeatureTag(LucideIcons.showerHead, 'Duş'),
        if (pitch.hasParking) const FeatureTag(LucideIcons.squareParking, 'Otopark'),
      ],
    ),
    if (pitch.description.isNotEmpty) PlainText(pitch.description),
    const SectionTitle('Adres'),
    AddressCard(
      pitch.address,
      '${pitch.districtName} / ${pitch.provinceName}',
      () => _openMap(pitch),
    ),
    const SectionTitle('Fiyatlar'),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        PriceCard(pitch.prices),
        NoteText(
          'Akşam fiyatı başlangıcı: ${Formats.hour(pitch.prices.eveningStartHour)}. '
          'Hafta sonu: cumartesi ve pazar.',
        ),
      ],
    ),
    const SectionTitle('Saat seç'),
  ];

  List<Widget> _reviews(PitchPage pitch) => [
    const SectionTitle('Yorumlar'),
    if (pitch.averageRating case final average?) ...[
      RatingSummary(average, pitch.reviewCount),
      for (final review in pitch.latestReviews) _reviewCard(review),
      CenteredLine(
        link: TextLink('Bütün yorumları gör (${Formats.count(pitch.reviewCount)})', _openReviews),
      ),
    ] else
      const NoteText('Henüz yorum yok.'),
  ];

  Widget _reviewCard(PitchReview review) => ReviewCard(
    review.authorName,
    Formats.turkey(review.createdAt),
    review.rating,
    review.comment,
    [
      for (final reply in review.replies)
        ReplyData(
          reply.authorName,
          Formats.turkey(reply.createdAt),
          reply.text,
          isBusiness: reply.byBusiness,
        ),
    ],
    today: _slots.today,
  );
}

/// Fotoğraf alanının, başlığın ve iki kartın iskeleti; geri düğmesi çalışır.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Yükleniyor',
    // Kısa ekranda iskelet taşmaz, altı kesilir.
    child: const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          PhotoHeader.loading(),
          ContentWidth(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                _PitchPageScreenState._side,
                16,
                _PitchPageScreenState._side,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: PartSpacing.defaultGap,
                children: [
                  SkeletonBox(190, 26, 6),
                  SkeletonBox(140, 14, 5),
                  SkeletonBox(230, 30, 8),
                  SkeletonCard(SkeletonCardKind.card),
                  SkeletonCard(SkeletonCardKind.card),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
