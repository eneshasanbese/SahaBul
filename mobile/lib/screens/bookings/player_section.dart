import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/booking_text.dart';
import '../../core/formats.dart';
import '../../core/map_link.dart';
import '../../core/routing/app_routes.dart';
import '../../models/ad.dart';
import '../../models/booking_detail.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/pitch/pitch_review_card.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import 'booking_info_card.dart';
import 'cancel_row.dart';

/// Rezervasyon ayrıntısında oyuncunun gördüğü parçalar.
List<Widget> playerSection(BuildContext context, BookingDetail booking, VoidCallback onCancel) {
  final pitchRow = AppRow(
    LucideIcons.landPlot,
    'Saha sayfası',
    onTap: () => context.push(AppRoutes.pitch(booking.pitchId)),
  );
  if (booking.cancellation case final cancellation?) {
    return [
      InfoCard([
        InfoItem('Tarih ve saat', '${BookingText.day(booking)} · ${BookingText.hours(booking)}'),
        InfoItem(
          'İptal eden',
          '${BookingText.canceller(cancellation.role)}, ${BookingText.date(cancellation.at)}',
        ),
        if (cancellation.reason case final reason?) InfoItem('Gerekçe', reason, isNote: true),
      ]),
      if (booking.refund case final refund?) ...[
        const SectionTitle('İade'),
        InfoCard([
          InfoItem('İade tutarı', Formats.money(refund.amount)),
          InfoItem('İade tarihi', BookingText.date(refund.at)),
        ]),
      ],
      RowCard([pitchRow]),
    ];
  }
  return [
    BookingInfoCard(booking),
    RowCard([
      pitchRow,
      if (!booking.ended)
        AppRow(
          LucideIcons.navigation,
          'Yol tarifi',
          kind: AppRowKind.external,
          onTap: () => _openMap(context, booking),
        ),
    ]),
    if (_adRow(context, booking) case final row?) RowCard([row]),
    if (!booking.ended) NoteText(_cancelNote(booking)),
    if (booking.cancellable) CancelRow(onCancel),
    if (booking.reviewable)
      const InfoBox('Maç nasıldı? Puanın ve yorumun diğer oyunculara yol gösterir.'),
    if (booking.review case final review?) ...[
      const SectionTitle('Değerlendirmen'),
      PitchReviewCard(review, today: Formats.today()),
    ],
  ];
}

/// Açık ilana veya ilan açmaya götürür; ikisi de yoksa `null`.
AppRow? _adRow(BuildContext context, BookingDetail booking) {
  if (booking.ad case final ad?) {
    return AppRow(
      LucideIcons.users,
      'İlanım',
      value: ad.status == AdStatus.full ? 'Doldu' : 'Açık · ${ad.openCount} yer',
      onTap: () => context.push(AppRoutes.ad(ad.id)),
    );
  }
  if (!booking.adAllowed) return null;
  return AppRow(
    LucideIcons.users,
    'İlan açıp oyuncu ara',
    onTap: () => context.push(AppRoutes.newAd(booking.id), extra: booking),
  );
}

String _cancelNote(BookingDetail booking) {
  if (booking.cancellable) {
    return 'Maça 3 saat kalana kadar iptal edersen ücretin tamamı iade edilir.';
  }
  return booking.started ? 'Maç oynanıyor, artık iptal edilemez.' : BookingText.windowClosed;
}

Future<void> _openMap(BuildContext context, BookingDetail booking) async {
  final opened = await MapLink.open(
    '${booking.address}, ${booking.districtName}, ${booking.provinceName}',
  );
  if (!opened && context.mounted) AppStrip.info(context, 'Harita açılamadı.');
}
