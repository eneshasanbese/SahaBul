import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/booking_detail.dart';
import '../../providers/booking_detail_provider.dart';
import '../../repositories/booking_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/status_tag.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/text/detail_title.dart';
import '../../widgets/text/inner_header.dart';
import 'cancel_sheet.dart';
import 'player_section.dart';
import 'review_sheet.dart';
import 'staff_section.dart';

/// Ekran 12: Rezervasyon ayrıntısı.
class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen(this.bookingId, {super.key});

  final int bookingId;

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late final _booking = BookingDetailProvider(
    BookingRepository(context.read<ApiClient>()),
    widget.bookingId,
  );

  @override
  void initState() {
    super.initState();
    _booking.load();
  }

  @override
  void dispose() {
    _booking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _booking.refresh,
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          const InnerHeader('Rezervasyon'),
          Expanded(
            child: StateBuilder(
              _booking,
              const _Skeleton(),
              const SizedBox.shrink(),
              (context, booking) => FormBody(
                _parts(context, booking),
                bottom: booking.reviewable
                    ? PrimaryButton(
                        'Değerlendir',
                        () => showReviewSheet(context, _booking, booking),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _parts(BuildContext context, BookingDetail booking) {
    void cancel() => showCancelSheet(context, _booking, booking);
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          _statusTag(booking),
          DetailTitle(
            booking.businessName,
            '${booking.pitchName} · ${booking.districtName}, ${booking.provinceName}',
          ),
        ],
      ),
      // Müşteri bilgisi yalnız işletmeye ve yöneticiye gelir.
      ...switch (booking.customer) {
        null => playerSection(context, booking, cancel),
        final customer => staffSection(context, booking, customer, cancel),
      },
    ];
  }

  Widget _statusTag(BookingDetail booking) {
    if (booking.cancellation != null) return const StatusTag('İptal edildi', StatusTone.negative);
    if (booking.ended) return const StatusTag('Oynandı', StatusTone.neutral);
    return const StatusTag('Kesinleşti', StatusTone.positive);
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 16, 18, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: PartSpacing.defaultGap,
      children: [
        SkeletonBox(84, 22, 6),
        SkeletonBox(210, 26, 6),
        SkeletonBox(160, 14, 5),
        SkeletonBox(double.infinity, 140, 14),
        SkeletonCard(SkeletonCardKind.card),
        SkeletonCard(SkeletonCardKind.card),
      ],
    ),
  );
}
