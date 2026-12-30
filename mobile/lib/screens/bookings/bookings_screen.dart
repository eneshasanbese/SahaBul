import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/booking_text.dart';
import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/ad.dart';
import '../../models/booking_summary.dart';
import '../../models/session_user.dart';
import '../../providers/bookings_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/cards/booking_card.dart';
import '../../widgets/cards/stars.dart';
import '../../widgets/cards/status_tag.dart';
import '../../widgets/filled_icon.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_tabs.dart';
import '../../widgets/text/main_header.dart';

/// Ekran 11: Rezervasyonlarım (FR-31).
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  late final _tabs = [
    for (final tab in BookingTab.values)
      BookingsProvider(BookingRepository(context.read<ApiClient>()), tab),
  ];
  late BookingsProvider _selected = _tabs.first;

  @override
  void initState() {
    super.initState();
    _selected.load();
  }

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: () => _selected.refresh(),
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          const MainHeader('Rezervasyonlarım'),
          AppTabs(const ['Gelecek', 'Geçmiş', 'İptal edilmiş'], _tabs.indexOf(_selected), _select),
          Expanded(
            child: StateBuilder(
              _selected,
              const _Skeleton(),
              _empty(),
              (_, _) => PagedList(_selected, (booking, _) => _card(booking)),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _empty() => switch (_selected.tab) {
    BookingTab.upcoming => const StatusView(
      LucideIcons.calendar,
      'Gelecek rezervasyonun yok',
      "Sahalar'dan boş bir saat seçip yerini ayırtabilirsin.",
    ),
    BookingTab.past => const StatusView(
      LucideIcons.calendar,
      'Geçmiş rezervasyonun yok',
      'Oynadığın maçlar burada görünür.',
    ),
    BookingTab.cancelled => const StatusView(
      LucideIcons.calendar,
      'İptal edilmiş rezervasyonun yok',
      'İptal edilen rezervasyonlar ve iadeleri burada görünür.',
    ),
  };

  Widget _card(BookingSummary booking) => BookingCard(
    Formats.turkey(booking.startsAt),
    booking.businessName,
    '${booking.pitchName} · ${booking.districtName}',
    price: booking.price,
    tag: _tag(booking),
    trailing: switch (booking.rating) {
      final rating? => Stars(rating, 12),
      null when booking.reviewable => const _ReviewHint(),
      null => null,
    },
    onTap: () => context.push(AppRoutes.booking(booking.id)),
  );

  Widget? _tag(BookingSummary booking) => switch (booking.cancelledBy) {
    UserRole.player => const StatusTag('Sen iptal ettin', StatusTone.neutral),
    final role? => StatusTag('${BookingText.canceller(role)} iptal etti', StatusTone.negative),
    null => switch (booking.adStatus) {
      AdStatus.open => const StatusTag('İlan açık', StatusTone.positive),
      AdStatus.full => const StatusTag('İlan doldu', StatusTone.neutral),
      AdStatus.closed || null => null,
    },
  };
}

/// Değerlendirme hakkı olan maçın işareti; ayrı dokunulmaz, kart ayrıntıyı açar.
class _ReviewHint extends StatelessWidget {
  const _ReviewHint();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      FilledIcon(FilledIconType.star, size: 14, color: context.colors.link),
      Text(
        'Değerlendir',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.link),
      ),
    ],
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 16, 18, 0),
    child: Column(
      spacing: 10,
      children: [
        SkeletonCard(SkeletonCardKind.booking),
        SkeletonCard(SkeletonCardKind.booking),
        SkeletonCard(SkeletonCardKind.booking),
        SkeletonCard(SkeletonCardKind.booking),
      ],
    ),
  );
}
