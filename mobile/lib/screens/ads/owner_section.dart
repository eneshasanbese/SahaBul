import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/ad.dart';
import '../../models/ad_detail.dart';
import '../../providers/ad_detail_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/icon_tap.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/incoming_request_card.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/person_row.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/cards/wanted_players_card.dart';
import '../../widgets/text/app_link.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import '../call.dart';
import 'ad_confirm_sheet.dart';

/// İlan ayrıntısında ilan sahibinin gördüğü parçalar (FR-52, FR-53, FR-72).
List<Widget> ownerSection(BuildContext context, AdDetailProvider provider, AdDetail ad) {
  final closed = ad.status == AdStatus.closed;
  return [
    if (_statusText(ad) case final text?) InfoBox(text),
    if (!closed) ...[
      const SectionTitle('Aranan oyuncular'),
      WantedPlayersCard([
        for (final row in ad.positions)
          WantedRow(
            row.position.label,
            row.level.label,
            row.feePerPerson,
            '${row.neededCount - row.openCount}/${row.neededCount}',
            full: row.full,
          ),
      ]),
      ..._requests(context, provider, ad),
    ],
    if (ad.participants.isNotEmpty) ...[
      SectionTitle('Katılanlar (${ad.participants.length})'),
      RowCard([for (final player in ad.participants) _participant(context, provider, ad, player)]),
    ],
    if (!closed) ...[
      const NoteText('Kabul ettiğin oyuncularla birbirinizin telefonunu görürsünüz.'),
      RowCard([
        AppRow(
          LucideIcons.x,
          'İlanı kapat',
          kind: AppRowKind.danger,
          onTap: () => _showCloseSheet(context, provider, ad),
        ),
      ]),
    ],
  ];
}

String? _statusText(AdDetail ad) => switch (ad.status) {
  AdStatus.open => null,
  AdStatus.full => 'Bütün yerler doldu. Biri ayrılırsa ilan yeniden açılır.',
  AdStatus.closed => switch (ad.closeReason) {
    null => 'Maça 30 dakikadan az kaldığı için ilan kapandı.',
    AdCloseReason.owner => 'İlanı kapattın.',
    AdCloseReason.bookingCancelled => 'Rezervasyon iptal edildiği için ilan kapandı.',
    AdCloseReason.removed => 'İlan yönetici tarafından kaldırıldı.',
    AdCloseReason.suspended => 'Hesabın askıya alındığı için ilan kapandı.',
  },
};

List<Widget> _requests(BuildContext context, AdDetailProvider provider, AdDetail ad) {
  if (ad.requests.isEmpty) {
    return [
      const SectionTitle('İstekler'),
      NoteText(
        ad.totalRequestCount == 0
            ? 'Henüz istek yok. Yeni istek gelince bildirim alırsın.'
            : 'Cevap bekleyen istek yok.',
      ),
    ];
  }
  return [
    SectionTitle('İstekler (${ad.requests.length})'),
    for (final request in ad.requests) _requestCard(context, provider, ad, request),
  ];
}

Widget _requestCard(
  BuildContext context,
  AdDetailProvider provider,
  AdDetail ad,
  AdRequest request,
) {
  final row = ad.positionOf(request.positionId);
  VoidCallback? answer(Future<bool> Function(int requestId) send) =>
      provider.answering ? null : () => _answer(context, provider, () => send(request.id));
  return IncomingRequestCard(
    request.playerName,
    '${row.label} için istek',
    onReject: answer(provider.reject),
    onAccept: row.full ? null : answer(provider.accept),
    note: row.full ? 'Bu satır dolu. Bir oyuncu ayrılırsa kabul edebilirsin.' : null,
  );
}

Future<void> _answer(
  BuildContext context,
  AdDetailProvider provider,
  Future<bool> Function() send,
) async {
  final changed = await send();
  if (!context.mounted) return;
  if (provider.answerError case final AppError error) {
    AppStrip.error(context, error, onRetry: () => _answer(context, provider, send));
  } else if (changed) {
    AppStrip.info(context, 'Bu istek artık cevap beklemiyor.');
  }
}

Widget _participant(
  BuildContext context,
  AdDetailProvider provider,
  AdDetail ad,
  AdParticipant player,
) {
  final removable = ad.status != AdStatus.closed && !ad.lastHour;
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 11),
    child: PersonRow(
      player.playerName,
      description: ad.positionOf(player.positionId).label,
      third: AppLink(Formats.phone(player.phone), () => call(context, player.phone), minHeight: 32),
      trailing: removable
          ? IconTap(
              LucideIcons.userMinus,
              '${player.playerName} çıkar',
              () => _showRemoveSheet(context, provider, ad, player),
              size: 20,
              area: 40,
              color: context.colors.danger,
            )
          : null,
    ),
  );
}

Future<void> _showRemoveSheet(
  BuildContext context,
  AdDetailProvider provider,
  AdDetail ad,
  AdParticipant player,
) => showAdConfirmSheet(
  context,
  provider,
  '${player.playerName} çıkarılsın mı?',
  '${ad.positionOf(player.positionId).label} satırındaki yer boşalır. '
      'Oyuncuya bildirim gider ve bu ilana yeniden istek gönderemez.',
  'Çıkar',
  () => provider.remove(player.requestId),
  errorTexts: const {
    'LAST_HOUR': 'Maça 1 saatten az kaldığı için oyuncu çıkarılamaz.',
    'AD_CLOSED': 'İlan kapandığı için oyuncu çıkarılamaz.',
  },
);

Future<void> _showCloseSheet(BuildContext context, AdDetailProvider provider, AdDetail ad) =>
    showAdConfirmSheet(
      context,
      provider,
      'İlan kapatılsın mı?',
      ad.requests.isEmpty && ad.participants.isEmpty
          ? 'İlan yeniden açılmaz.'
          : 'Bekleyen istekler düşer ve ilan yeniden açılmaz. Kabul ettiğin oyuncular maça '
                'katılmaya devam eder, telefonlar görünür kalır.',
      'İlanı kapat',
      provider.close,
    );
