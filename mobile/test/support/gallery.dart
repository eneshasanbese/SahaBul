import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/day_range.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/app_notification.dart';
import 'package:sahabul/models/calendar.dart';
import 'package:sahabul/models/complaint.dart';
import 'package:sahabul/models/day_slots.dart';
import 'package:sahabul/models/pitch_detail.dart';
import 'package:sahabul/models/pitch_status.dart';
import 'package:sahabul/models/report.dart';
import 'package:sahabul/models/session_user.dart';
import 'package:sahabul/models/user_summary.dart';
import 'package:sahabul/models/working_hours.dart';
import 'package:sahabul/widgets/account/brand_spinner.dart';
import 'package:sahabul/widgets/account/login_header.dart';
import 'package:sahabul/widgets/account/profile_header.dart';
import 'package:sahabul/widgets/account/splash_view.dart';
import 'package:sahabul/widgets/bars/app_strip.dart';
import 'package:sahabul/widgets/bars/bottom_bar.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/business/business_card.dart';
import 'package:sahabul/widgets/buttons/complaint_flag.dart';
import 'package:sahabul/widgets/buttons/header_flag.dart';
import 'package:sahabul/widgets/buttons/icon_link.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/buttons/secondary_button.dart';
import 'package:sahabul/widgets/buttons/secondary_button_pair.dart';
import 'package:sahabul/widgets/calendar/day_summary.dart';
import 'package:sahabul/widgets/calendar/slot_gap_note.dart';
import 'package:sahabul/widgets/calendar/slot_row.dart';
import 'package:sahabul/widgets/cards/app_card.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/cards/card_subtitle.dart';
import 'package:sahabul/widgets/cards/card_title.dart';
import 'package:sahabul/widgets/cards/complaint_card.dart';
import 'package:sahabul/widgets/cards/incoming_request_card.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/info_card.dart';
import 'package:sahabul/widgets/cards/invitation_card.dart';
import 'package:sahabul/widgets/cards/join_request_card.dart';
import 'package:sahabul/widgets/cards/person_row.dart';
import 'package:sahabul/widgets/cards/pitch_card.dart';
import 'package:sahabul/widgets/cards/player_ad_card.dart';
import 'package:sahabul/widgets/cards/quote_box.dart';
import 'package:sahabul/widgets/cards/rating_line.dart';
import 'package:sahabul/widgets/cards/rating_summary.dart';
import 'package:sahabul/widgets/cards/record_row.dart';
import 'package:sahabul/widgets/cards/reply_list.dart';
import 'package:sahabul/widgets/cards/reply_tile.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/cards/role_tag.dart';
import 'package:sahabul/widgets/cards/row_card.dart';
import 'package:sahabul/widgets/cards/stars.dart';
import 'package:sahabul/widgets/cards/status_card.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/cards/user_card.dart';
import 'package:sahabul/widgets/cards/wanted_players_card.dart';
import 'package:sahabul/widgets/fields/app_field.dart';
import 'package:sahabul/widgets/fields/app_text_area.dart';
import 'package:sahabul/widgets/fields/check_row.dart';
import 'package:sahabul/widgets/fields/code_field.dart';
import 'package:sahabul/widgets/fields/day_picker.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/filter_chips.dart';
import 'package:sahabul/widgets/fields/filter_row.dart';
import 'package:sahabul/widgets/fields/month_calendar.dart';
import 'package:sahabul/widgets/fields/password_field.dart';
import 'package:sahabul/widgets/fields/phone_field.dart';
import 'package:sahabul/widgets/fields/row_form.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/fields/star_picker.dart';
import 'package:sahabul/widgets/fields/switch_row.dart';
import 'package:sahabul/widgets/notification/day_header.dart';
import 'package:sahabul/widgets/notification/notification_card.dart';
import 'package:sahabul/widgets/payment/test_card_row.dart';
import 'package:sahabul/widgets/pitch/address_card.dart';
import 'package:sahabul/widgets/pitch/business_pitch_card.dart';
import 'package:sahabul/widgets/pitch/day_hours_row.dart';
import 'package:sahabul/widgets/pitch/favorite_pitch_card.dart';
import 'package:sahabul/widgets/pitch/feature_tag.dart';
import 'package:sahabul/widgets/pitch/photo_grid.dart';
import 'package:sahabul/widgets/pitch/photo_header.dart';
import 'package:sahabul/widgets/pitch/price_card.dart';
import 'package:sahabul/widgets/pitch/rating_link.dart';
import 'package:sahabul/widgets/pitch/slot_grid.dart';
import 'package:sahabul/widgets/report/income_card.dart';
import 'package:sahabul/widgets/report/occupancy_card.dart';
import 'package:sahabul/widgets/report/occupancy_table.dart';
import 'package:sahabul/widgets/sheets/app_sheet.dart';
import 'package:sahabul/widgets/sheets/confirm_sheet.dart';
import 'package:sahabul/widgets/sheets/conflict_sheet.dart';
import 'package:sahabul/widgets/sheets/decision_sheet.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/select_sheet.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/app_link.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';
import 'package:sahabul/widgets/text/body_text.dart';
import 'package:sahabul/widgets/text/centered_line.dart';
import 'package:sahabul/widgets/text/detail_title.dart';
import 'package:sahabul/widgets/text/inner_header.dart';
import 'package:sahabul/widgets/text/main_header.dart';
import 'package:sahabul/widgets/text/note_text.dart';
import 'package:sahabul/widgets/text/plain_text.dart';
import 'package:sahabul/widgets/text/section_title.dart';
import 'package:sahabul/widgets/text/step_line.dart';
import 'package:sahabul/widgets/text/text_link.dart';

/// Bileşenin galerideki örneği.
class GalleryItem {
  /// Kenar boşluklu sayfanın içinde durur.
  const GalleryItem(this.build) : fullWidth = false, open = null;

  /// Ekranın bir kenarından öbürüne uzanır.
  const GalleryItem.fullWidth(this.build) : fullWidth = true, open = null;

  /// Çizilmez, [open] ile ekranın üstünde açılır: pencere veya şerit.
  const GalleryItem.opened(this.open) : fullWidth = false, build = null;

  final WidgetBuilder? build;
  final bool fullWidth;
  final void Function(BuildContext context)? open;
}

const longWord = 'Afyonkarahisarlılaştıramadıklarımızdanmışsınızcasınaspor';

/// Pencerenin kaymayan başlığı ve düğmesi gibi, paragraf yazılmayan yerler için.
const longName = '$longWord Halı Saha';
const longText =
    '$longWord Halı Saha ve Spor Tesisleri Merkez Şubesi, kapalı saha, 7 kişilik, '
    'gündüz ve akşam açık; duş, otopark ve kafeterya vardır.';

final _today = DateTime.utc(2026, 12, 24);
final _lastYear = DateTime.utc(2025, 12, 20, 21);
final _saturday = DateTime.utc(2026, 12, 26, 21);

void _nothing() {}

void _ignore(int _) {}

const _flag = ComplaintFlag(complained: false, label: 'Yorumu şikâyet et', onTap: _nothing);
const _filledFlag = ComplaintFlag(complained: true, label: 'Yorumu şikâyet et', onTap: _nothing);

ComplaintSummary _complaint(ComplaintType type, [ComplaintResult? result]) => ComplaintSummary(
  id: 1,
  type: type,
  reason: ComplaintReason.misleading,
  reporterName: longText,
  createdAt: _lastYear,
  outcome: result == null ? null : (result: result, at: _lastYear),
  authorName: longText,
  text: type == ComplaintType.ad ? null : longText,
  businessName: longText,
  startsAt: _saturday,
);

final _replies = [
  ReplyData(longText, _lastYear, longText, isBusiness: true, flag: _flag),
  ReplyData('Ali Örgü', _saturday, 'Kısa cevap.', flag: _filledFlag),
  ReplyData('Can Su', _saturday, longText),
];

/// Beş saat; ikisi doludur.
final _slots = [
  for (var hour = 0; hour < 5; hour++)
    BookableSlot(
      startsAt: _saturday.add(Duration(hours: hour)),
      price: 1500,
      available: hour.isEven,
    ),
];

TextEditingController _controller([String text = '']) => TextEditingController(text: text);

const _positions = [
  AdCardRow('Fark etmez', 'Başlangıç', 10, 12345678.5),
  AdCardRow('Forvet', 'İyi', 2, 0),
  AdCardRow('Kaleci', 'Orta', 0, 150),
];

/// Dokunulan ve dokunulmayan kişi.
UserSummary _user(AccountStatus status, {DateTime? suspendedAt}) => UserSummary(
  id: 1,
  fullName: longText,
  email: longText,
  role: UserRole.owner,
  status: status,
  suspendedAt: suspendedAt,
  businessApproved: true,
);

const _invited = <InvitationCardPerson>[
  (
    name: longText,
    email: longText,
    tag: StatusTag('Kod kilitlendi', StatusTone.negative),
    onTap: _nothing,
  ),
  (name: longText, email: longText, tag: StatusTag('Kabul etti', StatusTone.positive), onTap: null),
];

const _wantedRows = [
  WantedRow(longText, longText, 12345678.5, '10 yer', full: false),
  WantedRow('Kaleci', 'Orta', 0, '1/2', full: false),
  WantedRow(longText, 'Başlangıç', 12345678.5, 'Doldu', full: true),
];

NotificationCard _notification({required bool read}) => NotificationCard(
  AppNotification(
    link: NotificationLink.fromPush(const {
      'notificationId': '1',
      'targetType': 'BOOKING',
      'targetId': '1',
    })!,
    type: NotificationType.bookingConfirmed,
    title: longText,
    body: longText,
    read: read,
    createdAt: _saturday,
  ),
  onTap: _nothing,
);

/// docs/05'teki adıyla her bileşen; yazıları bilerek uzundur.
final gallery = <String, GalleryItem>{
  'Ana başlık': GalleryItem.fullWidth(
    (_) => const MainHeader(longText, action: IconLink(LucideIcons.plus, 'Saha ekle', _nothing)),
  ),
  'İç başlık': GalleryItem.fullWidth(
    (_) => const InnerHeader(
      longText,
      step: '1/2',
      trailing: HeaderFlag(complained: false, label: 'İlanı şikâyet et', onTap: _nothing),
      onBack: _nothing,
    ),
  ),
  'İç başlık, pasif geri': GalleryItem.fullWidth(
    (_) => const InnerHeader(longText, back: HeaderBack.passive),
  ),
  'İç başlık, simgesiz': GalleryItem.fullWidth(
    (_) => const InnerHeader(longText, back: HeaderBack.none),
  ),
  'İlerleme çizgisi': GalleryItem.fullWidth((_) => const StepLine(3, 2)),
  'Sekme çubuğu': GalleryItem.fullWidth(
    (_) => AppTabs(const ['Bilgiler', 'Çalışma saatleri', 'Fiyatlar', longWord], 1, (_) {}),
  ),
  'Ayrıntı başlığı': GalleryItem((_) => const DetailTitle(longText, longText)),
  'Bölüm başlığı': GalleryItem((_) => const SectionTitle(longText, trailing: '3/5')),
  'Düz yazı': GalleryItem((_) => const PlainText(longText)),
  'Açıklama': GalleryItem((_) => const BodyText('**Kalın kısım.** $longText')),
  'Not': GalleryItem((_) => const NoteText(longText)),
  'Bağlantı': GalleryItem((_) => const AppLink(longText, _nothing)),
  'Pasif bağlantı': GalleryItem((_) => const AppLink(longText, null)),
  'Ortalı satır': GalleryItem(
    (_) => const CenteredLine(text: longText, link: TextLink(longText, _nothing)),
  ),
  'Ana düğme': GalleryItem((_) => const PrimaryButton(longText, _nothing)),
  'Tehlikeli düğme': GalleryItem((_) => const PrimaryButton(longText, _nothing, danger: true)),
  'İkincil düğme çifti': GalleryItem(
    (_) => const SecondaryButtonPair(
      SecondaryButton('Reddet', _nothing),
      SecondaryButton(longText, _nothing),
    ),
  ),
  'Pasif ikincil düğme': GalleryItem((_) => const SecondaryButton(longText, null)),
  'Simgeli bağlantı': GalleryItem((_) => const IconLink(LucideIcons.plus, longText, _nothing)),
  'Kart': GalleryItem((_) => const AppCard(Text(longText))),
  'Bilgi kutusu': GalleryItem(
    (_) => const InfoBox('**Kalın kısım.** $longText', link: TextLink('Test kartları', _nothing)),
  ),
  'Simgeli bilgi kutusu': GalleryItem(
    (_) => const InfoBox(longText, icon: LucideIcons.triangleAlert),
  ),
  'Bilgi kartı': GalleryItem(
    (_) => const InfoCard([
      InfoItem('İşletme adı', longText),
      InfoItem('Ret gerekçesi', longText, isNote: true),
    ]),
  ),
  'Satır kartı': GalleryItem(
    (_) => const RowCard([
      AppRow(LucideIcons.user, 'Ad soyad', onTap: _nothing),
      AppRow(LucideIcons.landPlot, longText, onTap: _nothing),
    ]),
  ),
  'Satır': GalleryItem((_) => const AppRow(LucideIcons.landPlot, longText, onTap: _nothing)),
  'Değerli satır': GalleryItem(
    (_) => const AppRow(LucideIcons.star, longText, value: longText, onTap: _nothing),
  ),
  'Etiketli satır': GalleryItem(
    (_) => const AppRow(
      LucideIcons.users,
      longText,
      tag: StatusTag('Onay bekliyor', StatusTone.neutral),
    ),
  ),
  'Çıkış satırı': GalleryItem(
    (_) => const AppRow(
      LucideIcons.logOut,
      longText,
      kind: AppRowKind.danger,
      busy: true,
      onTap: _nothing,
    ),
  ),
  'Tehlikeli satır': GalleryItem(
    (_) => const AppRow(LucideIcons.x, longText, kind: AppRowKind.danger, onTap: _nothing),
  ),
  'Dış bağlantı satırı': GalleryItem(
    (_) =>
        const AppRow(LucideIcons.navigation, longText, kind: AppRowKind.external, onTap: _nothing),
  ),
  'Rol etiketi': GalleryItem((_) => const RoleTag(longText)),
  'Durum etiketi': GalleryItem((_) => const StatusTag(longText, StatusTone.negative)),
  'Kayıt satırı': GalleryItem(
    (_) => const RecordRow(LucideIcons.calendar, longText, longText, onTap: _nothing),
  ),
  'Saha kartı': GalleryItem(
    (_) => PitchCard(
      'https://test/1',
      const [CardTitle(longText), CardSubtitle(longText), RatingLine(4.6, 12345678)],
      bottom: const Text('12.345.678,50–99.999.999,50 TL'),
      corner: const Icon(LucideIcons.heart),
      onTap: () {},
    ),
  ),
  'Favori saha kartı': GalleryItem(
    (_) => const FavoritePitchCard(
      'https://test/1',
      longText,
      longText,
      rating: RatingLine(4.6, 12345678),
      price: Text('12.345.678,50–99.999.999,50 TL'),
      onRemove: _nothing,
      onTap: _nothing,
    ),
  ),
  'Görünmeyen favori kartı': GalleryItem(
    (_) => const FavoritePitchCard.hidden(null, longText, longText, onRemove: _nothing),
  ),
  'Puan satırı': GalleryItem((_) => const RatingLine(4.6, 12345678)),
  'Yıldızlar': GalleryItem((_) => const Stars(4, 16)),
  'Puan özeti': GalleryItem((_) => const RatingSummary(4.6, 12345678, title: longText)),
  'Yorum kartı': GalleryItem(
    (_) => ReviewCard(
      longText,
      _lastYear,
      4,
      longText,
      _replies,
      today: _today,
      flag: _flag,
      onReply: _nothing,
    ),
  ),
  'Şikâyet bayrağı': GalleryItem((_) => const Row(children: [_flag, _filledFlag])),
  'Başlık bayrağı': GalleryItem(
    (_) => const Row(
      children: [
        HeaderFlag(complained: false, label: 'İlanı şikâyet et', onTap: _nothing),
        HeaderFlag(complained: true, label: 'İlanı şikâyet et', onTap: _nothing),
      ],
    ),
  ),
  'Cevap listesi': GalleryItem((_) => ReplyList(_replies, today: _today)),
  'Alıntı kutusu': GalleryItem((_) => const QuoteBox('Mehmet Ş.', longText)),
  'Rezervasyon kartı': GalleryItem(
    (_) => BookingCard(
      _saturday,
      longText,
      longText,
      price: 12345678.5,
      tag: const StatusTag('İşletme iptal etti', StatusTone.negative),
      trailing: const Stars(4, 12),
      onTap: _nothing,
    ),
  ),
  'İlan kartı': GalleryItem(
    (_) => PlayerAdCard(
      _saturday,
      longText,
      longText,
      _positions,
      tag: const StatusTag('Cevap bekliyor', StatusTone.neutral),
      onTap: _nothing,
    ),
  ),
  'İstek kartı': GalleryItem(
    (_) => JoinRequestCard(
      _saturday,
      longText,
      longText,
      longText,
      'Başlangıç',
      const StatusTag('Maç iptal edildi', StatusTone.negative),
      onTap: _nothing,
    ),
  ),
  'Aranan oyuncular kartı': GalleryItem(
    (_) => const Column(
      spacing: 12,
      children: [
        WantedPlayersCard(_wantedRows, selected: 0, onSelect: _ignore),
        WantedPlayersCard(_wantedRows),
      ],
    ),
  ),
  'Gelen istek kartı': GalleryItem(
    (_) => const Column(
      spacing: 12,
      children: [
        IncomingRequestCard(longText, longText, onReject: _nothing, onAccept: _nothing),
        IncomingRequestCard(longText, longText, onReject: _nothing, onAccept: null, note: longText),
      ],
    ),
  ),
  'Davet kartı': GalleryItem(
    (_) => const Column(
      spacing: 12,
      children: [
        InvitationCard(longText, longText, StatusTag('Açık', StatusTone.positive), _invited),
        InvitationCard(longText, longText, StatusTag('Doldu', StatusTone.neutral), _invited),
        InvitationCard(longText, longText, StatusTag('Süresi doldu', StatusTone.neutral), _invited),
      ],
    ),
  ),
  'İşletme kartı': GalleryItem(
    (_) => const BusinessCard(
      longText,
      longText,
      longText,
      tag: StatusTag(longText, StatusTone.negative),
      onTap: _nothing,
    ),
  ),
  'Kullanıcı kartı': GalleryItem(
    (_) => Column(
      spacing: 10,
      children: [
        UserCard(_user(AccountStatus.active), onTap: _nothing),
        UserCard(_user(AccountStatus.active, suspendedAt: DateTime.utc(2026)), onTap: _nothing),
        UserCard(_user(AccountStatus.unverified), onTap: _nothing),
      ],
    ),
  ),
  'Şikâyet kartı': GalleryItem(
    (_) => Column(
      spacing: 10,
      children: [
        for (final complaint in [
          _complaint(ComplaintType.reply),
          _complaint(ComplaintType.review, ComplaintResult.contentRemoved),
          _complaint(ComplaintType.ad, ComplaintResult.rejected),
        ])
          ComplaintCard(complaint, today: _today, onTap: _nothing),
      ],
    ),
  ),
  'Durum kartı': GalleryItem(
    (_) => const StatusCard(
      StatusTag('Reddedildi', StatusTone.negative),
      '**Gerekçe:** $longText',
      row: AppRow(LucideIcons.x, longText, kind: AppRowKind.danger, onTap: _nothing),
    ),
  ),
  'Kişi satırı': GalleryItem(
    (_) => const PersonRow(
      longText,
      description: longText,
      third: Text('+90 500 111 22 33'),
      trailing: SizedBox.square(dimension: 40, child: Icon(LucideIcons.userMinus)),
    ),
  ),
  'Alan': GalleryItem((_) => AppField(longText, _controller(longText), helper: longText)),
  'Hatalı alan': GalleryItem((_) => AppField('Ad', _controller(), hint: longWord, error: longText)),
  'Pasif alan': GalleryItem((_) => AppField('Ad', _controller(longText), enabled: false)),
  'Metin alanı': GalleryItem(
    (_) => AppTextArea(longText, _controller(longText), 500, helper: longText),
  ),
  'Yıldız seçici': GalleryItem(
    (_) => Column(
      children: [
        StarPicker(longText, null, (_) {}),
        StarPicker('Puanın', 3, (_) {}),
        StarPicker('Puanın', null, (_) {}, error: longText),
      ],
    ),
  ),
  'Parola alanı': GalleryItem(
    (_) => PasswordField('Parola', _controller(longText), error: longText),
  ),
  'Telefon alanı': GalleryItem(
    (_) => PhoneField(_controller('500 111 22 33'), label: longText, error: longText),
  ),
  'Kod alanı': GalleryItem((_) => CodeField(_controller('123'))),
  'Hatalı kod alanı': GalleryItem((_) => CodeField(_controller('123456'), error: longText)),
  'Alan çifti': GalleryItem(
    (_) => FieldPair(
      SelectField(longText, longText, _nothing, error: ''),
      AppField('Son kullanma tarihi', _controller()),
      error: longText,
    ),
  ),
  'Seçim alanı': GalleryItem(
    (_) => const SelectField(longText, longText, _nothing, helper: longText),
  ),
  'Pasif seçim alanı': GalleryItem((_) => const SelectField('İlçe', null, null)),
  'Parçalı seçici': GalleryItem(
    (_) => SegmentedPicker(
      const ['Fark etmez', 'Kapalı saha', 'Açık saha ve çok uzun bir seçenek'],
      1,
      (_) {},
      label: longText,
    ),
  ),
  'Arama alanı': GalleryItem(
    (_) => SearchField(_controller(longText), longText, onFilter: _nothing, filterCount: 12),
  ),
  'Filtre satırı': GalleryItem((_) => const FilterRow(longText, _nothing, 3)),
  'Filtre etiketi': GalleryItem(
    (_) => const FilterChips([
      FilterItem('En az 4 puan', _nothing),
      FilterItem('12.345–99.999 TL', _nothing),
      FilterItem(longText, _nothing),
    ]),
  ),
  'Onay kutusu': GalleryItem((_) => CheckRow(longText, true, (_) {}, error: longText)),
  'Satır formu': GalleryItem(
    (_) => RowForm(longText, [
      const SelectField('Mevki', null, _nothing),
      AppField('Kişi sayısı', _controller('2')),
    ], onRemove: _nothing),
  ),
  'Ay takvimi': GalleryItem(
    (_) => MonthCalendar(
      _today,
      DayRange(DateTime.utc(2026, 12, 3), DateTime.utc(2026, 12, 24)),
      (day) => !day.isAfter(_today),
      (_) {},
      range: true,
    ),
  ),
  'Gün seçici': GalleryItem.fullWidth(
    (_) => DayPicker(
      [for (var i = -30; i <= 14; i++) _today.add(Duration(days: i))],
      _today,
      _today,
      (_) {},
    ),
  ),
  'Şerit': GalleryItem.opened(
    (context) =>
        AppStrip.error(context, const ConnectionError(), text: longText, onRetry: _nothing),
  ),
  'Bilgi şeridi': GalleryItem.opened((context) => AppStrip.info(context, longText)),
  'Seçim çubuğu': GalleryItem.fullWidth(
    (_) => const SelectionBar(
      Text(longText),
      'kişi başı 12.345.678,50 TL',
      PrimaryButton(longText, _nothing),
    ),
  ),
  'Alt çubuk': GalleryItem.fullWidth((_) => const BottomBar(PrimaryButton(longText, _nothing))),
  'Anahtar satırı': GalleryItem(
    (_) => RowCard([
      SwitchRow(icon: LucideIcons.showerHead, longText, true, (_) {}),
      SwitchRow(longText, false, (_) {}),
    ]),
  ),
  'Fotoğraf ızgarası': GalleryItem(
    (_) => Column(
      children: [
        PhotoGrid(const ['a', 'b', 'c', 'd'], onTap: (_) {}, onAdd: _nothing),
        PhotoGrid(const ['a'], onTap: (_) {}, onAdd: _nothing, uploading: true),
      ],
    ),
  ),
  'Fotoğraf alanı': GalleryItem.fullWidth(
    (_) => const Column(
      children: [
        PhotoHeader([]),
        PhotoHeader(['a', 'b', 'c', 'd', 'e'], favorite: true, onFavorite: _nothing),
        PhotoHeader.loading(),
      ],
    ),
  ),
  'Puan bağlantısı': GalleryItem(
    (_) => const Column(
      children: [RatingLink(4.6, 12345678, _nothing), RatingLink(null, 0, _nothing)],
    ),
  ),
  'Özellik etiketi': GalleryItem((_) => const FeatureTag(LucideIcons.warehouse, longText)),
  'Adres kartı': GalleryItem((_) => const AddressCard(longText, longText, _nothing)),
  'Fiyat kartı': GalleryItem(
    (_) => const PriceCard(
      PitchPrices(
        weekdayDay: 900,
        weekdayEvening: 12345678.5,
        weekendDay: 1200,
        weekendEvening: 99999999.5,
        eveningStartHour: 18,
      ),
    ),
  ),
  'Saat kutuları': GalleryItem((_) => SlotGrid(_slots, _slots.first, (_) {})),
  'İşletme saha kartı': GalleryItem(
    (_) => const BusinessPitchCard(
      null,
      longText,
      longText,
      averageRating: 4.7,
      reviewCount: 12345678,
      status: PitchStatus.hoursMissing,
      onTap: _nothing,
    ),
  ),
  'Gün saati satırı': GalleryItem(
    (_) => const RowCard([
      DayHoursRow('Çarşamba', DayHours(10, 2), _nothing, changed: true),
      DayHoursRow('Perşembe', DayHours.closed(), _nothing),
      DayHoursRow(longText, null, _nothing, changed: true),
    ]),
  ),
  'Gün özeti': GalleryItem((_) => DaySummary(_saturday, '1.234 rezervasyon · 5.678 boş saat')),
  'Saat satırı': GalleryItem(
    (_) => Column(
      spacing: 10,
      children: [
        for (final type in SlotType.values)
          for (final started in [false, true])
            for (final onTap in [_nothing, null])
              SlotRow(
                CalendarSlot(
                  type,
                  _saturday,
                  started: started,
                  customerName: longText,
                  closedByName: longText,
                  price: 12345678.5,
                  holdExpiresAt: _saturday,
                ),
                onTap: onTap,
              ),
      ],
    ),
  ),
  'Saat arası notu': GalleryItem((_) => const SlotGapNote('02:00–10:00 arası kapalı')),
  'Pencere': GalleryItem.opened(
    (context) => showAppSheet<void>(
      context,
      (_) => SheetFrame(
        longName,
        [AppField('Ad', _controller(longText), error: longText), const SectionTitle(longText)],
        link: const TextLink('Temizle', _nothing),
        under: const NoteText(longName),
        footer: const PrimaryButton(longName, _nothing),
        error: longName,
      ),
    ),
  ),
  'Kayan form penceresi': GalleryItem.opened(
    (context) => showAppSheet<void>(
      context,
      (_) => SheetFrame(
        'Filtrele',
        [for (var i = 0; i < 12; i++) AppField('Alan $i', _controller())],
        footer: const PrimaryButton('Uygula', _nothing),
        fullHeight: true,
      ),
    ),
  ),
  'Test kartı satırı': GalleryItem((_) => const TestCardRow(longText, longText, _nothing)),
  'Seçenek satırı': GalleryItem((_) => const OptionRow(longText, true, _nothing)),
  'Seçim penceresi': GalleryItem.opened(
    (context) => showSelectSheet<int>(
      context,
      longName,
      () => [for (var i = 0; i < 40; i++) SelectOption(i, '$i $longText')],
      selected: 20,
      first: const SelectOption(-1, longText),
      search: longText,
      emptyText: longText,
    ),
  ),
  'Onay penceresi': GalleryItem.opened(
    (context) => showConfirmSheet(
      context,
      longName,
      longText,
      longName,
      longName,
      () async => true,
      extra: const InfoBox(longText),
    ),
  ),
  'Karar penceresi': GalleryItem.opened(
    (context) => showDecisionSheet(
      context,
      longName,
      const [
        SectionTitle(longText),
        InfoCard([InfoItem(longText, longText)]),
      ],
      tag: const StatusTag(longName, StatusTone.neutral),
      reject: 'Reddet',
      approve: longName,
    ),
  ),
  'Çakışma penceresi': GalleryItem.opened(
    (context) => showConflictSheet(context, longName, longText, [
      SlotConflict.booking(
        id: 1,
        startsAt: _saturday,
        customerName: longText,
        byPhone: true,
        price: 12345678.5,
      ),
      for (var i = 0; i < 9; i++)
        SlotConflict.pendingPayment(startsAt: _saturday, freeAt: _saturday),
    ]),
  ),
  'Durum görünümü': GalleryItem(
    (_) => const StatusView(
      LucideIcons.wifiOff,
      longText,
      longText,
      button: PrimaryButton('Yeniden dene', _nothing),
      link: TextLink(longText, _nothing),
    ),
  ),
  'Bekleyen durum görünümü': GalleryItem((_) => const StatusView.waiting(longText, longText)),
  'İskelet': GalleryItem(
    (_) => Column(
      children: [
        const SkeletonBox(140, 14, 5),
        for (final kind in SkeletonCardKind.values) SkeletonCard(kind),
      ],
    ),
  ),
  'Küçük yükleniyor işareti': GalleryItem((_) => const SmallSpinner()),
  'Giriş başlığı': GalleryItem.fullWidth((_) => const LoginHeader()),
  'Açılış görünümü': GalleryItem.fullWidth((_) => const SizedBox(height: 400, child: SplashView())),
  'Yükleniyor işareti': GalleryItem((_) => const BrandSpinner()),
  'Profil başı': GalleryItem((_) => const ProfileHeader(longText, 'Sistem yöneticisi')),
  'Doluluk kartı': GalleryItem((_) => const OccupancyCard(100, longText)),
  'Gelir kartı': GalleryItem(
    (_) => const IncomeCard([
      IncomeItem('Uygulama', longText, 9876543210.55),
      IncomeItem('Telefon', longText, 0),
    ], 9876543210.55),
  ),
  'Doluluk tablosu': GalleryItem(
    (_) => const OccupancyTable([
      OccupancyRow(0, [0, 21, 41, 61, 100, null, 100]),
      OccupancyRow(23, [100, 100, 100, 100, 100, 100, 100]),
    ]),
  ),
  'Gün başlığı': GalleryItem((_) => const DayHeader(longText, first: false)),
  'Bildirim kartı': GalleryItem((_) => _notification(read: true)),
  'Okunmamış bildirim kartı': GalleryItem((_) => _notification(read: false)),
};
