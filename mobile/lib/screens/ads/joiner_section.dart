import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/ad.dart';
import '../../models/ad_detail.dart';
import '../../providers/ad_detail_provider.dart';
import '../../widgets/buttons/icon_tap.dart';
import '../../widgets/cards/ad_tags.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/person_row.dart';
import '../../widgets/cards/status_card.dart';
import '../../widgets/cards/wanted_players_card.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import '../call.dart';
import 'ad_confirm_sheet.dart';

const _lastHour = 'Maça 1 saatten az kaldığı için vazgeçemezsin.';

/// İlan ayrıntısında katılmak isteyenin gördüğü parçalar (FR-51, FR-53, FR-54).
List<Widget> joinerSection(BuildContext context, AdDetailProvider provider, AdDetail ad) => [
  const SectionTitle('Aranan oyuncular'),
  _wantedPlayers(provider, ad),
  ...switch (ad.myRequest) {
    null => _beforeRequest(ad),
    final request => _requestParts(context, provider, ad, request),
  },
];

/// Satırlar yalnız istek gönderilmeden seçilir.
Widget _wantedPlayers(AdDetailProvider provider, AdDetail ad) {
  final selected = provider.selected;
  return WantedPlayersCard(
    [
      for (final row in ad.positions)
        WantedRow(
          row.position.label,
          row.level.label,
          row.feePerPerson,
          row.full ? 'Doldu' : '${row.openCount} yer',
          full: row.full,
        ),
    ],
    selected: selected == null ? null : ad.positions.indexOf(selected),
    onSelect: ad.myRequest == null ? (index) => provider.select(ad.positions[index].id) : null,
  );
}

List<Widget> _beforeRequest(AdDetail ad) => [
  if (ad.lastHour)
    const InfoBox(
      '**Maça 1 saatten az kaldı.** İsteğin kabul edilirse katılımdan vazgeçemezsin.',
      icon: LucideIcons.triangleAlert,
    ),
  const InfoBox(
    'Ücreti sahada ilan sahibine ödersin; uygulama tahsil etmez. '
    'İsteğin kabul edilirse birbirinizin telefonunu görürsünüz.',
    textAlign: TextAlign.center,
  ),
];

List<Widget> _requestParts(
  BuildContext context,
  AdDetailProvider provider,
  AdDetail ad,
  MyRequest request,
) {
  final (text, row, note) = _statusOf(context, provider, ad, request);
  return [
    const SectionTitle('İsteğin'),
    StatusCard(requestTag(request.status, matchCancelled: request.matchCancelled), text, row: row),
    if (note != null) NoteText(note),
    if (request.ownerPhone case final phone?) ...[
      const SectionTitle('İlan sahibi'),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 11),
        PersonRow(
          ad.ownerName,
          description: Formats.phone(phone),
          trailing: IconTap(
            LucideIcons.phone,
            'Ara',
            () => call(context, phone),
            size: 20,
            area: 40,
            color: context.colors.link,
          ),
        ),
      ),
    ],
  ];
}

/// Durum kartının yazısı, tehlikeli satırı ve kartın altındaki not.
(String, AppRow?, String?) _statusOf(
  BuildContext context,
  AdDetailProvider provider,
  AdDetail ad,
  MyRequest request,
) {
  final row = ad.positionOf(request.positionId).label;
  switch (request.status) {
    case JoinRequestStatus.pending:
      final sentAt = Formats.dateAt(Formats.turkey(request.createdAt), today: Formats.today());
      return (
        '$row satırı için $sentAt gönderdin.',
        _dangerRow('İsteği geri çek', () => _showWithdrawSheet(context, provider, request)),
        null,
      );
    case JoinRequestStatus.accepted:
      if (request.matchCancelled) {
        return ('Rezervasyon iptal edildiği için ilan kapandı.', null, null);
      }
      if (ad.ended) return ('$row olarak maça katıldın.', null, null);
      final joined = '$row olarak maça katılıyorsun.';
      if (ad.started) return (joined, null, 'Maç oynanıyor, artık vazgeçemezsin.');
      if (ad.lastHour) return (joined, null, _lastHour);
      return (
        joined,
        _dangerRow('Katılımdan vazgeç', () => _showLeaveSheet(context, provider, request)),
        'Maça 1 saat kalana kadar vazgeçebilirsin.',
      );
    case JoinRequestStatus.rejected ||
        JoinRequestStatus.removed ||
        JoinRequestStatus.withdrawn ||
        JoinRequestStatus.left ||
        JoinRequestStatus.dropped:
      return ('Bu ilana yeniden istek gönderemezsin.', null, null);
  }
}

AppRow _dangerRow(String text, VoidCallback onTap) =>
    AppRow(LucideIcons.x, text, kind: AppRowKind.danger, onTap: onTap);

Future<void> _showWithdrawSheet(
  BuildContext context,
  AdDetailProvider provider,
  MyRequest request,
) => showAdConfirmSheet(
  context,
  provider,
  'İstek geri çekilsin mi?',
  'Bu ilana yeniden istek gönderemezsin.',
  'İsteği geri çek',
  () => provider.withdraw(request.id),
);

Future<void> _showLeaveSheet(BuildContext context, AdDetailProvider provider, MyRequest request) =>
    showAdConfirmSheet(
      context,
      provider,
      'Katılımdan vazgeçilsin mi?',
      'Yerin boşalır ve ilan sahibine bildirim gider. Bu ilana yeniden istek gönderemezsin.',
      'Katılımdan vazgeç',
      () => provider.leave(request.id),
      cancelLabel: 'Katılmaya devam et',
      errorTexts: const {'LAST_HOUR': _lastHour},
    );
