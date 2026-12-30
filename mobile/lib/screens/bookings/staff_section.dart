import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/booking_text.dart';
import '../../core/formats.dart';
import '../../core/phone_link.dart';
import '../../models/booking_detail.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/text/section_title.dart';
import 'booking_info_card.dart';
import 'cancel_row.dart';

/// Rezervasyon ayrıntısında sahibin, çalışanın ve yöneticinin gördüğü parçalar
/// (FR-30, FR-69).
List<Widget> staffSection(
  BuildContext context,
  BookingDetail booking,
  BookingCustomer customer,
  VoidCallback onCancel,
) => [
  BookingInfoCard(booking),
  const SectionTitle('Müşteri'),
  InfoCard([
    InfoItem('Ad soyad', customer.fullName),
    InfoItem('Kaynak', switch (customer.enteredBy) {
      null => 'Uygulama, kartla ödendi',
      final name => 'Telefon, $name girdi',
    }),
    if (booking.cancellation case final cancellation?) ...[
      InfoItem('İptal eden', '${cancellation.name}, ${BookingText.date(cancellation.at)}'),
      if (cancellation.reason case final reason?) InfoItem('Gerekçe', reason, isNote: true),
    ],
  ]),
  RowCard([
    AppRow(
      LucideIcons.phone,
      Formats.phone(customer.phone),
      kind: AppRowKind.external,
      onTap: () => _call(context, customer.phone),
    ),
  ]),
  if (booking.cancellable) CancelRow(onCancel),
];

Future<void> _call(BuildContext context, String phone) async {
  final opened = await PhoneLink.open(phone);
  if (!opened && context.mounted) AppStrip.info(context, 'Arama uygulaması açılamadı.');
}
